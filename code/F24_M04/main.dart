import 'dart:io';

import 'policy.dart';

Future<void> main() async {
  final now = DateTime.utc(2026);
  final sessions = {
    'demo-a': (user: 'a', expiresAt: now.add(const Duration(minutes: 1))),
    'demo-old': (user: 'a', expiresAt: now),
  };
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    final values = request.headers['x-demo-session'];
    final token = values?.length == 1 ? values!.single : null;
    final response = request.response;
    response.statusCode = accessStatus(
      token,
      request.uri.pathSegments.length == 1
          ? request.uri.pathSegments.single
          : '',
      sessions,
      now,
    );
    if (response.statusCode == 401) {
      response.headers.set('www-authenticate', 'Demo realm="local"');
    }
    await response.close();
  });
  final client = HttpClient();
  try {
    for (final (token, owner) in [
      (null, 'a'),
      ('demo-old', 'a'),
      ('demo-a', 'b'),
      ('demo-a', 'a'),
    ]) {
      final request = await client.getUrl(
        Uri.http('127.0.0.1:${server.port}', '/$owner'),
      );
      if (token != null) request.headers.set('x-demo-session', token);
      final response = await request.close();
      await response.drain<void>();
      print(response.statusCode);
    }
  } finally {
    client.close(force: true);
    await server.close(force: true);
  }
}
