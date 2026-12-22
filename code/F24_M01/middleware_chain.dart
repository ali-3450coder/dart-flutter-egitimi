import 'dart:convert';
import 'dart:io';

import 'server.dart';

/// İkinci ara katman: tek değerli `x-api-key` başlığı yoksa 400 ile keser.
/// `getOnly` ile zincirlendiğinde hangi ara katmanın önce çalıştığı,
/// hangisinin daha sonra devreye girdiğini gözlemlemek için kullanılır.
Handler requireApiKey(Handler next) {
  return (request) async {
    final values = request.headers['x-api-key'];
    if (values == null || values.length != 1) {
      request.response.statusCode = HttpStatus.badRequest;
      request.response.headers.set('x-reject-reason', 'missing-api-key');
      await request.response.close();
      return;
    }
    await next(request);
  };
}

Future<HttpServer> startChainedServer(int port) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  server.listen(
    getOnly(
      requireApiKey((request) async {
        request.response.write('tamam');
        await request.response.close();
      }),
    ),
  );
  return server;
}

Future<void> main() async {
  final server = await startChainedServer(0);
  final client = HttpClient();
  try {
    final authority = '127.0.0.1:${server.port}';

    // 1) POST + anahtar yok: dış ara katman (getOnly) önce çalışır, 405 döner.
    final post = await client.postUrl(Uri.http(authority, '/'));
    final postResponse = await post.close();
    await postResponse.drain<void>();
    print('${postResponse.statusCode} ${postResponse.headers.value('allow')}');

    // 2) GET + anahtar yok: getOnly geçer, requireApiKey keser, 400 döner.
    final getNoKey = await client.getUrl(Uri.http(authority, '/'));
    final getNoKeyResponse = await getNoKey.close();
    await getNoKeyResponse.drain<void>();
    print(
      '${getNoKeyResponse.statusCode} '
      '${getNoKeyResponse.headers.value('x-reject-reason')}',
    );

    // 3) GET + anahtar var: her iki ara katman da geçer, rota çalışır.
    final getWithKey = await client.getUrl(Uri.http(authority, '/'));
    getWithKey.headers.set('x-api-key', 'demo');
    final getWithKeyResponse = await getWithKey.close();
    final body = await utf8.decoder.bind(getWithKeyResponse).join();
    print('${getWithKeyResponse.statusCode} $body');
  } finally {
    client.close(force: true);
    await server.close(force: true);
  }
}
