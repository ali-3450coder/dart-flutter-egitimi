import 'dart:convert';
import 'dart:io';

import 'server.dart';

Future<void> main() async {
  final server = await startServer(0);
  final client = HttpClient();
  try {
    final uri = Uri.http('127.0.0.1:${server.port}', '/health');
    final response = await (await client.getUrl(uri)).close();
    final body = await utf8.decoder.bind(response).join();
    print('${response.statusCode} $body');
  } finally {
    client.close(force: true);
    await server.close(force: true);
  }
}
