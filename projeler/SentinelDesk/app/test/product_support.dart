import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Flutter widget testinin 400 döndüren sahte ağı yerine yalnız bu yerel test zonunda gerçek IO.
class LocalHttpOverrides extends HttpOverrides {}

class ProductHarness {
  late Directory temp;
  late String database;
  late String admin;
  late String analyst;
  late String viewer;
  late String other;
  Process? server;
  late Uri endpoint;
  final python = Platform.environment['PYTHON_BIN'] ?? 'python';
  final dart = Platform.environment['DART_BIN'] ?? 'dart';

  Future<String> provision(String role, String team) async {
    final result = await Process.run(python, [
      '-X',
      'utf8',
      '-B',
      '../product_store.py',
      database,
      'provision',
      role,
      team,
    ]);
    if (result.exitCode != 0) throw StateError('Identity provisioning failed');
    return (result.stdout as String).trim();
  }

  Future<void> open({String fault = 'none'}) async {
    if (Platform.environment['DART_BIN'] == null ||
        Platform.environment['PYTHON_BIN'] == null) {
      throw StateError(
        'Bu test çıplak `flutter test` ile çalışmaz; gerçek backend ve Python '
        'ortamını (DART_BIN, PYTHON_BIN) veren sarmalayıcıyı kullan: '
        'python -X utf8 -B projeler/SentinelDesk/product_check.py test',
      );
    }
    await Directory('.dart_tool/product-tests').create(recursive: true);
    temp = await Directory('.dart_tool/product-tests').createTemp('sqlite_');
    database = '${temp.absolute.path}/events.sqlite';
    admin = await provision('admin', 'ops');
    analyst = await provision('analyst', 'ops');
    viewer = await provision('viewer', 'ops');
    other = await provision('analyst', 'other');
    await start(fault: fault);
    final result = await request('POST', '/import', admin);
    if (result.status != 200) throw StateError('Synthetic import failed');
  }

  Future<void> start({String fault = 'none'}) async {
    server = await Process.start(dart, [
      '../backend.dart',
      database,
      '0',
      fault,
    ]);
    server!.stderr.drain<void>();
    final first = await server!.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first
        .timeout(const Duration(seconds: 10));
    if (!RegExp(r'^READY [0-9]+$').hasMatch(first))
      throw StateError('Backend unavailable');
    endpoint = Uri.http('127.0.0.1:${first.substring(6)}', '/');
  }

  Future<({int status, String body})> request(
    String method,
    String path,
    String? token, {
    String? body,
  }) async {
    final client = HttpClient();
    try {
      return await (() async {
        final req = await client.openUrl(method, endpoint.replace(path: path));
        if (token != null) req.headers.set('Authorization', 'Bearer $token');
        if (body != null) {
          req.contentLength = utf8.encode(body).length;
          req.write(body);
        }
        final res = await req.close();
        return (
          status: res.statusCode,
          body: await res.transform(utf8.decoder).join(),
        );
      })().timeout(const Duration(seconds: 8));
    } finally {
      client.close(force: true);
    }
  }

  Future<void> stop() async {
    server?.kill();
    if (server != null) await server!.exitCode;
    server = null;
  }

  Future<void> close() async {
    await stop();
    if (await temp.exists()) await temp.delete(recursive: true);
  }
}
