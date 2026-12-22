import 'dart:async';
import 'dart:io';

class Fixture {
  final HttpServer server;
  final jobs = <Future<void>>[];
  final errors = <Object>[];
  final conditions = <String?>[];
  int version = 1;
  int mode = 200;
  int hits = 0;
  bool large = false;
  String policy = 'private, max-age=10';
  Completer<void>? hold;
  Completer<void>? errorHold;
  final entered = Completer<void>();
  final released = Completer<void>();
  Fixture._(this.server);

  static Future<Fixture> start() async {
    final fixture = Fixture._(
      await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
    );
    fixture.server.listen(
      (request) {
        final job = fixture.handle(request);
        fixture.jobs.add(job);
        job.then<void>(
          (_) {},
          onError: (Object error, StackTrace stack) {
            fixture.errors.add(error);
          },
        );
      },
      onError: (Object error) {
        fixture.errors.add(error);
      },
    );
    return fixture;
  }

  Uri get uri => Uri(
    scheme: 'http',
    host: '127.0.0.1',
    port: server.port,
    path: '/report',
  );

  Future<void> handle(HttpRequest request) async {
    hits++;
    final condition = request.headers.value('If-None-Match');
    conditions.add(condition);
    final auth = request.headers.value('Authorization');
    final user = auth == 'Bearer fixture-alice'
        ? 'alice'
        : auth == 'Bearer fixture-bob'
        ? 'bob'
        : null;
    final tag = '"$user-v$version"';
    final body = 'çay $user v$version';
    if (hold != null) {
      if (!entered.isCompleted) entered.complete();
      await hold!.future;
      hold = null;
    }
    final response = request.response;
    response.headers.contentType = ContentType.text;
    response.headers.set('Cache-Control', policy);
    response.headers.set('ETag', tag);
    if (user == null || mode == 401) {
      response.statusCode = 401;
      response.headers.set('WWW-Authenticate', 'Bearer realm="fixture"');
    } else if (mode != 200) {
      response.statusCode = mode;
    } else if (condition == tag) {
      response.statusCode = 304;
    } else {
      response.statusCode = 200;
      response.write(large ? List<String>.filled(257, 'x').join() : body);
    }
    final errorGate = errorHold;
    if (errorGate != null && response.statusCode >= 400) {
      // Header gelir, gövde bilerek tamamlanmaz: client status-first reddetmeli.
      response.contentLength = 2;
      response.bufferOutput = false;
      try {
        response.add([
          120,
        ]); // İlk byte gelir, ikinci byte gate açılana dek yok.
        await response.flush();
        await errorGate.future;
        await response.close();
      } on IOException {
        // Client ret sonrası kapandığı için eksik fixture gövdesi beklenen hata.
      }
      return;
    }
    await response.close();
    if (entered.isCompleted && !released.isCompleted) released.complete();
  }

  Future<void> dispose() async {
    if (errorHold != null && !errorHold!.isCompleted) errorHold!.complete();
    if (hold != null && !hold!.isCompleted) hold!.complete();
    await server.close(force: true);
    await Future.wait(jobs);
    if (errors.isNotEmpty) throw StateError('handler_failed');
  }
}
