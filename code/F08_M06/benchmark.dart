import 'dart:convert';
import 'dart:io';

import 'fixture_source.dart';
import 'runner.dart';

Future<void> main(List<String> args) async {
  final source = FixtureSource(Directory.fromUri(Platform.script.resolve('.')));
  final output = StringBuffer();
  final errors = StringBuffer();
  final timer = Stopwatch()..start();
  final code = await execute(
    args,
    open: source.open,
    writeOut: output.write,
    writeError: errors.write,
  );
  timer.stop();
  final peak = ProcessInfo.maxRss;
  print(
    jsonEncode({
      'exit': code,
      'report': output.toString(),
      'stderr': errors.toString(),
      'elapsed_us': timer.elapsedMicroseconds,
      'max_rss_bytes': peak,
      'runtime': Platform.version,
      'os': Platform.operatingSystem,
    }),
  );
  exitCode = code;
}
