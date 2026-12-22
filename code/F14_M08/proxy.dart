import 'dart:async';
import 'dart:convert';
import 'dart:io';

const fixtureCredential = 'fixture-vendor-only';
const fixtureCaller = 'fixture-alice-token';

Future<List<int>> bounded(
  Stream<List<int>> stream,
  int limit, {
  bool drainOverflow = false,
}) async {
  final bytes = <int>[];
  var exceeded = false;
  await for (final chunk in stream) {
    if (exceeded || bytes.length + chunk.length > limit) {
      exceeded = true;
      if (!drainOverflow) throw const FormatException('body_limit');
      continue;
    }
    bytes.addAll(chunk);
  }
  if (exceeded) throw const FormatException('body_limit');
  return bytes;
}

class Fixture {
  final HttpServer vendor;
  final HttpServer proxy;
  final int Function() now;
  final jobs = <Future<void>>[];
  final errors = <Object>[];
  final logs = <String>[];
  int vendorHits = 0;
  bool vendorValid = true;
  int vendorMode = 200;
  bool vendorOversize = false;
  int window = 0;
  int spent = 0;
  Fixture._(this.vendor, this.proxy, this.now);

  static bool mayRead(String principal, String owner) => principal == owner;

  static Future<Fixture> start(int Function() now) async {
    final vendor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    try {
      final proxy = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final fixture = Fixture._(vendor, proxy, now);
      fixture.watch(vendor, fixture.vendorRequest);
      fixture.watch(proxy, fixture.proxyRequest);
      return fixture;
    } catch (_) {
      await vendor.close(force: true);
      rethrow;
    }
  }

  void watch(HttpServer server, Future<void> Function(HttpRequest) handler) {
    server.listen(
      (request) {
        final job = handler(request);
        jobs.add(job);
        job.then<void>(
          (_) {},
          onError: (Object error, StackTrace stack) {
            errors.add(error);
          },
        );
      },
      onError: (Object error) {
        errors.add(error);
      },
    );
  }

  Uri uri(String path) =>
      Uri(scheme: 'http', host: '127.0.0.1', port: proxy.port, path: path);

  Future<void> reply(HttpRequest request, int status, String body) async {
    logs.add('status=$status');
    request.response.statusCode = status;
    request.response.headers.contentType = ContentType.text;
    request.response.headers.set('Cache-Control', 'no-store');
    request.response.write(body);
    await request.response.close();
  }

  Future<void> vendorRequest(HttpRequest request) async {
    vendorHits++;
    vendorValid =
        vendorValid &&
        request.method == 'GET' &&
        request.uri.path == '/fixed-report' &&
        !request.uri.hasQuery &&
        request.headers.value('X-Api-Key') == fixtureCredential &&
        request.headers.value('Authorization') == null;
    request.response.statusCode = vendorMode;
    request.response.headers.set('X-Private-Key', fixtureCredential);
    if (vendorMode == 302) {
      request.response.headers.set('Location', '/unexpected');
    }
    request.response.write(
      vendorOversize
          ? List<String>.filled(257, 'x').join()
          : jsonEncode({'report': 'çay raporu', 'private': fixtureCredential}),
    );
    await request.response.close();
  }

  Future<void> proxyRequest(HttpRequest request) async {
    if (request.method != 'GET')
      return await reply(request, 405, 'method_not_allowed');
    if (request.uri.path != '/reports/alice' &&
        request.uri.path != '/reports/bob') {
      return await reply(request, 404, 'not_found');
    }
    if (request.uri.hasQuery ||
        request.headers.value('X-Api-Key') != null ||
        request.headers.value('X-Upstream-Url') != null) {
      return await reply(request, 400, 'unsupported_input');
    }
    if (request.headers.value('Authorization') != 'Bearer $fixtureCaller') {
      request.response.headers.set('WWW-Authenticate', 'Bearer realm="proxy"');
      return await reply(request, 401, 'unauthenticated');
    }
    if (!mayRead('alice', request.uri.pathSegments.last)) {
      return await reply(request, 403, 'forbidden');
    }
    try {
      final body = await bounded(
        request,
        32,
        drainOverflow: true,
      ).timeout(const Duration(seconds: 2));
      if (body.isNotEmpty) return await reply(request, 400, 'body_not_allowed');
    } on FormatException {
      return await reply(request, 413, 'request_too_large');
    } on TimeoutException {
      return await reply(request, 408, 'request_timeout');
    }
    final currentWindow = now() ~/ 10;
    if (currentWindow != window) {
      window = currentWindow;
      spent = 0;
    }
    if (spent >= 2) return await reply(request, 429, 'rate_limited');
    spent++;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    try {
      final target = Uri(
        scheme: 'http',
        host: '127.0.0.1',
        port: vendor.port,
        path: '/fixed-report',
      );
      final outbound = await client
          .getUrl(target)
          .timeout(const Duration(seconds: 2));
      outbound.followRedirects = false;
      outbound.headers.set('X-Api-Key', fixtureCredential);
      final response = await outbound.close().timeout(
        const Duration(seconds: 2),
      );
      final bytes = await bounded(
        response,
        256,
      ).timeout(const Duration(seconds: 2));
      if (response.statusCode != 200)
        return await reply(request, 502, 'upstream_failed');
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic> || decoded['report'] is! String) {
        return await reply(request, 502, 'upstream_failed');
      }
      return await reply(request, 200, decoded['report'] as String);
    } on IOException {
      return await reply(request, 502, 'upstream_failed');
    } on FormatException {
      return await reply(request, 502, 'upstream_failed');
    } on TimeoutException {
      return await reply(request, 502, 'upstream_failed');
    } finally {
      client.close(force: true);
    }
  }

  Future<void> dispose() async {
    await proxy.close(force: true);
    await vendor.close(force: true);
    await Future.wait(jobs);
    if (errors.isNotEmpty) throw StateError('handler_failed');
  }
}
