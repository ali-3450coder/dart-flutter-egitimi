import 'dart:io';

import 'server.dart';

Future<void> main() async {
  try {
    await startServer(-1);
    throw StateError('Negatif port kabul edildi.');
  } on RangeError {
    // Bağlanmadan önce port doğrulandı.
  }
  final server = await startServer(0);
  final client = HttpClient();
  try {
    final authority = '127.0.0.1:${server.port}';
    final post = await client.postUrl(Uri.http(authority, '/health'));
    final rejected = await post.close();
    await rejected.drain<void>();
    if (rejected.statusCode != 405 ||
        rejected.headers.value('allow') != 'GET') {
      throw StateError('Middleware sözleşmesi uyuşmadı.');
    }
    final get = await client.getUrl(Uri.http(authority, '/missing'));
    final missing = await get.close();
    await missing.drain<void>();
    if (missing.statusCode != 404)
      throw StateError('Rota sözleşmesi uyuşmadı.');
    print('Yerel HTTP ret ve rota kuralları doğrulandı.');
  } finally {
    client.close(force: true);
    await server.close(force: true);
  }
}
