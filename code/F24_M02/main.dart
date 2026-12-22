import 'dart:convert';
import 'dart:io';

import 'validator.dart';

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    final response = request.response;
    if (request.uri.path != '/items') {
      response.statusCode = HttpStatus.notFound;
    } else if (request.method != 'GET') {
      response.statusCode = HttpStatus.methodNotAllowed;
      response.headers.set('allow', 'GET');
    } else {
      final limit = readLimit(request.uri);
      response.headers.contentType = ContentType.json;
      if (limit == null) {
        response.statusCode = HttpStatus.badRequest;
        response.write(jsonEncode({'error': 'invalid_limit'}));
      } else {
        response.write(jsonEncode({'limit': limit}));
      }
    }
    await response.close();
  });
  final client = HttpClient();
  try {
    final authority = '127.0.0.1:${server.port}';
    for (final query in [
      'limit=1',
      'limit=20',
      'limit=21',
      '',
      'limit=1&limit=2',
    ]) {
      final uri = Uri.parse('http://$authority/items?$query');
      final response = await (await client.getUrl(uri)).close();
      if (response.headers.contentType?.mimeType != 'application/json') {
        throw StateError('Yanıt türü uyuşmadı.');
      }
      final body = await utf8.decoder.bind(response).join();
      print('${response.statusCode} $body');
    }
  } finally {
    client.close(force: true);
    await server.close(force: true);
  }
}
