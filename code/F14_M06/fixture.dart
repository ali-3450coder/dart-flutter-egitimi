import 'dart:io';

import 'sessions.dart';

class Fixture {
  final HttpServer server;
  final Sessions sessions;
  final jobs = <Future<void>>[];
  final errors = <Object>[];
  Fixture._(this.server, this.sessions);

  static Future<Fixture> start(Sessions sessions) async {
    final fixture = Fixture._(
      await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
      sessions,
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

  Uri uri(String path) =>
      Uri(scheme: 'http', host: '127.0.0.1', port: server.port, path: path);

  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    response.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
    response.headers.contentType = ContentType.text;
    final header = request.headers.value(HttpHeaders.authorizationHeader);
    // Bu dar fixture yalnız tek Bearer header kabul eder; query token okunmaz.
    final match = header == null
        ? null
        : RegExp(
            r'^Bearer ([A-Za-z0-9._~-]+)$',
            caseSensitive: false,
          ).firstMatch(header);
    final token = match?.group(1);
    var status = 404;
    var body = 'not_found';
    if (request.method == 'POST' && request.uri.path == '/refresh') {
      final pair = token == null ? null : sessions.rotate(token);
      status = pair == null ? 401 : 200;
      // Yalnız yerel test: access/refresh response body'de, loglarda değil.
      body = pair == null
          ? 'invalid_refresh'
          : '${pair.access}\n${pair.refresh}';
    } else if ((request.method == 'GET' &&
            request.uri.pathSegments.length == 2 &&
            request.uri.pathSegments.first == 'notes') ||
        (request.method == 'POST' && request.uri.path == '/logout')) {
      final ticket = sessions.authenticate(token);
      if (ticket == null) {
        status = 401;
        body = 'unauthenticated';
        response.headers.set(
          'WWW-Authenticate',
          header == null
              ? 'Bearer realm="fixture"'
              : 'Bearer realm="fixture", error="invalid_token"',
        );
      } else if (request.uri.path == '/logout') {
        sessions.revoke(ticket);
        status = 204;
        body = '';
      } else if (!sessions.mayRead(
        ticket.family.principal,
        request.uri.pathSegments.last,
      )) {
        status = 403;
        body = 'forbidden';
      } else {
        status = 200;
        body = 'çay notu';
      }
    }
    response.statusCode = status;
    response.write(body);
    await response.close();
  }

  Future<void> dispose() async {
    await server.close(force: true);
    await Future.wait(jobs);
    if (errors.isNotEmpty) throw StateError('handler_failed');
  }
}
