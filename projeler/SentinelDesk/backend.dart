import 'dart:async';
import 'dart:convert';
import 'dart:io';

// P1'in mühürlü kayıt doğrulayıcısı değişmeden gerçek aktarım sınırında kullanılır.
import 'events.dart' as logscope;

class StoreFailure implements Exception {
  const StoreFailure(this.denied);
  final bool denied;
}

class ProductBackend {
  ProductBackend(this.database, {this.fault = 'none'});

  final String database;
  final String fault;
  final root = File.fromUri(Platform.script).parent;
  int aiAttempts = 0;
  int activeAi = 0;
  int completedAi = 0;

  Future<Map<String, dynamic>> store(String op, String token) async {
    final python = Platform.environment['PYTHON_BIN'] ?? 'python';
    final process = await Process.start(
      python,
      [
        '-X',
        'utf8',
        '-B',
        '${root.path}/product_store.py',
        database,
        'request',
      ],
      environment: {'PYTHONDONTWRITEBYTECODE': '1'},
    );
    final output = process.stdout.transform(utf8.decoder).join();
    final errors = process.stderr.drain<void>();
    try {
      return await (() async {
        process.stdin.write(jsonEncode({'op': op, 'token': token}));
        await process.stdin.close();
        final code = await process.exitCode;
        await errors;
        final text = await output;
        if (code != 0) throw StoreFailure(code == 3);
        return jsonDecode(text) as Map<String, dynamic>;
      })().timeout(const Duration(seconds: 3));
    } finally {
      process.kill();
      await process.exitCode;
      await errors;
      await output;
    }
  }

  Future<void> validateFixtures() async {
    for (final name in ['ops', 'other']) {
      final lines = await File('${root.path}/fixtures/$name.jsonl')
          .readAsLines();
      for (var i = 0; i < lines.length; i++) {
        logscope.parseEvent(utf8.encode(lines[i]), i + 1);
      }
    }
  }

  Future<void> reply(HttpResponse response, int status, Object value) async {
    response.statusCode = status;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(value));
    await response.close();
  }

  Future<void> rejectBody(HttpResponse response, int status) async {
    // HttpResponse.close gövdeyi boşaltmayı bekleyebilir. Yasak chunked gövdeyi
    // beklemeden sabit cevabı yazıp yalnız bu bağlantıyı kapat.
    final socket = await response
        .detachSocket(writeHeaders: false)
        .timeout(const Duration(seconds: 2));
    try {
      final body = utf8.encode('{"error":"BODY_NOT_ALLOWED"}');
      final reason = status == 413 ? 'Payload Too Large' : 'Bad Request';
      socket.add(
        ascii.encode(
          'HTTP/1.1 $status $reason\r\nConnection: close\r\nContent-Type: application/json\r\nContent-Length: ${body.length}\r\nCache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\n\r\n',
        ),
      );
      socket.add(body);
      await socket.flush().timeout(const Duration(seconds: 1));
    } finally {
      socket.destroy();
    }
  }

  Future<void> explain(HttpResponse response, List<dynamic> events) async {
    aiAttempts++;
    activeAi++;
    try {
      response.headers.contentType = ContentType(
        'application',
        'x-ndjson',
        charset: 'utf-8',
      );
      response.bufferOutput = false;
      // Ara parça UI'da hiçbir zaman tamamlanmış açıklama sayılmaz.
      response.writeln(
        jsonEncode({'type': 'delta', 'text': 'Yerel fake AI hazırlanıyor.'}),
      );
      await response.flush();
      if (fault == 'slow') {
        await Future<void>.delayed(const Duration(seconds: 6));
        return; // Süresi geçen provider cevabını sonradan başarı yapma.
      }
      if (fault == 'interrupt_always' ||
          (fault == 'interrupt_once' && aiAttempts == 1)) {
        return; // HTTP biter ama complete çerçevesi yok: istemci başarısız saymalı.
      }
      final visible = events
          .map((e) => (e as Map<String, dynamic>)['id'] as String)
          .toSet();
      final sources = visible.take(4).toList();
      if (fault == 'foreign') sources.add('evt_${'0' * 64}');
      if (sources.isEmpty ||
          sources.length > 4 ||
          sources.toSet().length != sources.length ||
          !sources.every(visible.contains)) {
        response.writeln(jsonEncode({'type': 'error'}));
        return;
      }
      if (fault == 'oversize') {
        response.writeln(jsonEncode({'type': 'delta', 'text': 'x' * 17000}));
        return;
      }
      if (fault == 'frames') {
        for (var i = 0; i < 40; i++) {
          response.writeln(jsonEncode({'type': 'delta', 'text': 'x'}));
        }
        return;
      }
      final groups = events
          .map((e) => (e as Map<String, dynamic>)['group'])
          .toSet()
          .length;
      response.writeln(
        jsonEncode({
          'type': 'complete',
          'title':
              'Yerel fake AI: ${events.length} sentetik olay, $groups servis grubu. Bu bir neden kanıtı değildir.',
          'sources': sources,
        }),
      );
      await response.flush();
      completedAi++;
    } finally {
      activeAi--;
      await response.close();
    }
  }

  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    response.headers.set('Cache-Control', 'no-store');
    response.headers.set('X-Content-Type-Options', 'nosniff');
    try {
      // Bu küçük API hiçbir kullanıcı gövdesi kabul etmez; yalnız sabit fixture aktarılır.
      if (request.headers.chunkedTransferEncoding ||
          request.contentLength > 0) {
        await rejectBody(response, request.contentLength > 4096 ? 413 : 400);
        return;
      }
      final bodyBytes = await (() async {
        await for (final chunk in request) {
          if (chunk.isNotEmpty) return chunk.length;
        }
        return 0;
      })().timeout(const Duration(seconds: 2));
      if (bodyBytes > 0) {
        response.persistentConnection = false;
        await reply(response, bodyBytes > 4096 ? 413 : 400, {
          'error': 'BODY_NOT_ALLOWED',
        });
        return;
      }
      final headers = request.headers[HttpHeaders.authorizationHeader];
      final match = headers != null && headers.length == 1
          ? RegExp(r'^Bearer ([0-9a-f]{64})$').firstMatch(headers.single)
          : null;
      if (match == null) {
        await reply(response, 403, {'error': 'FORBIDDEN'});
        return;
      }
      final token = match[1]!;
      if (request.uri.hasQuery || request.uri.hasFragment) {
        await reply(response, 404, {'error': 'NOT_FOUND'});
      } else if (request.method == 'POST' && request.uri.path == '/import') {
        // Kimlik/rol kontrolü fixture okunmadan önce yapılır; import kendi içinde tekrar kontrol eder.
        final auth = await store('health', token);
        if (auth['role'] != 'admin') throw const StoreFailure(true);
        await validateFixtures();
        await reply(response, 200, await store('import', token));
      } else if (request.method == 'GET' && request.uri.path == '/events') {
        await reply(response, 200, await store('events', token));
      } else if (request.method == 'GET' &&
          request.uri.path == '/explanation') {
        final rows = await store('explain', token);
        await explain(response, rows['events'] as List<dynamic>);
      } else if (request.method == 'GET' && request.uri.path == '/health') {
        await store('health', token);
        await reply(response, 200, {
          'activeAi': activeAi,
          'attempts': aiAttempts,
          'completed': completedAi,
        });
      } else {
        await reply(response, 404, {'error': 'NOT_FOUND'});
      }
    } on StoreFailure catch (failure) {
      await reply(response, failure.denied ? 403 : 503, {
        'error': failure.denied ? 'FORBIDDEN' : 'UNAVAILABLE',
      });
    } on TimeoutException {
      response.persistentConnection = false;
      await reply(response, 408, {'error': 'REQUEST_TIMEOUT'});
    } catch (_) {
      // Sır, ham fixture, yol ve adapter hata detayı HTTP'ye/loga taşınmaz.
      try {
        await reply(response, 503, {'error': 'UNAVAILABLE'});
      } catch (_) {
        await response.close();
      }
    }
  }
}

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.length > 3) {
    stderr.writeln(
      'Usage: dart backend.dart DATABASE [PORT] [none|interrupt_once|interrupt_always|foreign|slow|oversize|frames]',
    );
    exitCode = 2;
    return;
  }
  final fault = args.length == 3 ? args[2] : 'none';
  if (!{
    'none',
    'interrupt_once',
    'interrupt_always',
    'foreign',
    'slow',
    'oversize',
    'frames',
  }.contains(fault)) {
    exitCode = 2;
    return;
  }
  final product = ProductBackend(File(args.first).absolute.path, fault: fault);
  final server = await HttpServer.bind(
    InternetAddress.loopbackIPv4,
    args.length >= 2 ? int.parse(args[1]) : 0,
  );
  server.idleTimeout = const Duration(seconds: 5);
  print('READY ${server.port}');
  await for (final request in server) {
    await product.handle(request);
  }
}
