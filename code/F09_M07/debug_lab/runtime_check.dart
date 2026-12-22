import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:vm_service/vm_service.dart';
import 'package:vm_service/vm_service_io.dart';

Future<void> main() async {
  final original = File('lib/main.dart').readAsStringSync();
  final fixture = Directory.systemTemp.createTempSync('f09m07_');
  Process? runner;
  VmService? vm;
  String? runningApp;
  try {
    for (final name in ['pubspec.yaml', 'pubspec.lock']) {
      File(name).copySync('${fixture.path}/$name');
    }
    Directory('${fixture.path}/lib').createSync();
    final active = File('${fixture.path}/lib/main.dart')
      ..writeAsStringSync(original);
    final environment = {
      ...Platform.environment,
      'CI': 'true',
      'FLUTTER_SUPPRESS_ANALYTICS': 'true',
    };
    final flutter = Platform.environment['FLUTTER_BIN'] ?? 'flutter';
    final pub = await Process.run(
      flutter,
      ['pub', 'get', '--offline'],
      workingDirectory: fixture.path,
      environment: environment,
      runInShell: true,
    );
    if (pub.exitCode != 0) throw StateError('${pub.stdout}${pub.stderr}');
    runner = await Process.start(
      flutter,
      ['run', '-d', 'flutter-tester', '--machine', '--no-pub', '--no-dds'],
      workingDirectory: fixture.path,
      environment: environment,
      runInShell: true,
    );
    final app = Completer<String>();
    final debug = Completer<String>();
    final started = Completer<void>();
    final replies = <int, Completer<Map<String, dynamic>>>{};
    var sequence = 0;
    runner.stderr.transform(utf8.decoder).listen(stderr.write);
    runner.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          stdout.writeln('RUNTIME $line');
          if (!line.startsWith('[{')) return;
          for (final value in jsonDecode(line) as List<dynamic>) {
            final item = value as Map<String, dynamic>;
            if (item['event'] == 'app.start') {
              app.complete(item['params']['appId'] as String);
            }
            if (item['event'] == 'app.debugPort') {
              debug.complete(item['params']['wsUri'] as String);
            }
            if (item['event'] == 'app.started') started.complete();
            if (item['id'] case final int id) {
              replies.remove(id)?.complete(item);
            }
          }
        });
    final appId = await app.future.timeout(const Duration(seconds: 90));
    runningApp = appId;
    vm = await vmServiceConnectUri(
      await debug.future.timeout(const Duration(seconds: 90)),
    );
    await started.future.timeout(const Duration(seconds: 90));
    final service = vm;
    Future<void> command(bool full, {int expectedCode = 0}) async {
      final id = ++sequence;
      final response = Completer<Map<String, dynamic>>();
      replies[id] = response;
      runner!.stdin.writeln(
        jsonEncode([
          {
            'id': id,
            'method': 'app.restart',
            'params': {'appId': appId, 'fullRestart': full, 'pause': false},
          },
        ]),
      );
      final result = await response.future.timeout(const Duration(seconds: 90));
      if (result.containsKey('error')) throw StateError('$result');
      if ((result['result'] as Map<String, dynamic>)['code'] != expectedCode) {
        throw StateError('Beklenmeyen reload sonucu: $result');
      }
    }

    Future<Isolate> isolate() async =>
        service.getIsolate((await service.getVM()).isolates!.single.id!);
    Future<String> eval(String expression) async {
      final state = await isolate();
      final result = await service.evaluate(
        state.id!,
        state.rootLib!.id!,
        expression,
      );
      if (result is ErrorRef) throw StateError(result.message!);
      return (result as InstanceRef).valueAsString ?? '$result';
    }

    Future<void> ready() async {
      for (var i = 0; i < 100; i++) {
        if (await eval('debugPanel != null') == 'true') return;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      throw StateError('State kurulmadı');
    }

    Future<void> expect(String expression, String expected) async {
      final actual = await eval(expression);
      if (actual != expected) {
        throw StateError('$expression = $actual; expected $expected');
      }
      stdout.writeln('PROOF $expression = $actual');
    }

    await ready();
    await eval('Future.microtask(debugPanel!.increment)');
    await eval('Future.microtask(debugPanel!.increment)');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await expect('debugPanel!.count', '2');
    active.writeAsStringSync(
      original
          .replaceAll('Sürüm A', 'Sürüm B')
          .replaceAll('seed = 10;', 'seed = 20;'),
    );
    await command(false);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await expect('debugPanel!.count', '2');
    await expect('debugPanel!.seed', '10');
    await expect('debugPanel!.version', 'Sürüm B');
    stdout.writeln('PROOF hot reload: compiler/VM count=2 seed=10');
    final valid = active.readAsStringSync();
    active.writeAsStringSync('$valid\nvoid broken( {');
    await command(false, expectedCode: 1);
    await expect('debugPanel!.count', '2');
    stdout.writeln('PROOF rejected syntax reload: old runtime count=2');
    active.writeAsStringSync(valid);
    await command(false);
    stdout.writeln('PROOF repaired source reload accepted');
    await command(true);
    await ready();
    await expect('debugPanel!.count', '0');
    await expect('debugPanel!.seed', '20');
    stdout.writeln('PROOF hot restart: new State count=0 seed=20');
    final state = await isolate();
    final script = (await service.getScripts(state.id!)).scripts!
        .firstWhere((s) => s.uri == 'package:debug_lab/main.dart');
    final line =
        original
            .split('\n')
            .indexWhere((s) => s.contains('final after = before + 1;')) +
        1;
    await service.streamListen(EventStreams.kDebug);
    final pause = service.onDebugEvent.firstWhere(
      (e) => e.kind == EventKind.kPauseBreakpoint,
    );
    final bp = await service.addBreakpoint(state.id!, script.id!, line);
    final invocation = eval('Future.microtask(debugPanel!.increment)');
    await pause.timeout(const Duration(seconds: 20));
    var frame = (await service.getStack(state.id!)).frames!.first;
    final before =
        frame.vars!.firstWhere((v) => v.name == 'before').value as InstanceRef;
    if (before.valueAsString != '0') throw StateError('before != 0');
    stdout.writeln('PROOF breakpoint increment: before=0');
    for (var attempt = 0; attempt < 4; attempt++) {
      final step = service.onDebugEvent.firstWhere(
        (e) => e.kind == EventKind.kPauseBreakpoint,
      );
      await service.resume(state.id!, step: StepOption.kOver);
      await step.timeout(const Duration(seconds: 20));
      frame = (await service.getStack(state.id!)).frames!.first;
      stdout.writeln(
        'PROOF stepOver stop: line=${frame.location?.line}; locals=${frame.vars!.map((v) => v.name).join(',')}',
      );
      if (frame.vars!.any((v) => v.name == 'after')) break;
    }
    final after =
        frame.vars!.firstWhere((v) => v.name == 'after').value as InstanceRef;
    if (after.valueAsString != '1') throw StateError('after != 1');
    stdout.writeln('PROOF stepOver: after=1');
    await service.removeBreakpoint(state.id!, bp.id!);
    await service.resume(state.id!);
    await invocation;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await expect('debugPanel!.count', '1');
    runner.stdin.writeln(
      jsonEncode([
        {
          'id': ++sequence,
          'method': 'app.stop',
          'params': {'appId': appId},
        },
      ]),
    );
    await runner.exitCode.timeout(const Duration(seconds: 20));
    if (File('lib/main.dart').readAsStringSync() != original) {
      throw StateError('Kaynak değişti');
    }
    stdout.writeln('PROOF original source unchanged; runtime complete');
  } catch (error, stack) {
    stderr.writeln('RUNTIME FAILURE $error\n$stack');
    rethrow;
  } finally {
    await vm?.dispose();
    if (runner != null && runningApp != null) {
      runner.stdin.writeln(
        jsonEncode([
          {
            'id': 999,
            'method': 'app.stop',
            'params': {'appId': runningApp},
          },
        ]),
      );
      await runner.exitCode.timeout(
        const Duration(seconds: 20),
        onTimeout: () => -1,
      );
    }
    runner?.kill();
    for (var i = 0; i < 6 && fixture.existsSync(); i++) {
      try {
        fixture.deleteSync(recursive: true);
      } on FileSystemException {
        if (i == 5) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
  }
}
