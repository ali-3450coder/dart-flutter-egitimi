import 'dart:convert';
import 'dart:io';

// HTTP yanıtı bir taşıma hatasından farklı olarak durum kodu taşır.
String classify(int status) {
  if (status >= 200 && status < 300) return 'success';
  if (status >= 400 && status < 500) return 'client-error';
  if (status >= 500 && status < 600) return 'server-error';
  return 'other';
}

void check(bool value, String label) {
  if (!value) throw StateError(label);
}

Future<String> exchange(HttpClient client, Uri uri) async {
  final request = await client.postUrl(uri);
  request.headers.contentType = ContentType('text', 'plain', charset: 'utf-8');
  request.headers.set('x-lab', 'native');
  request.add(utf8.encode('İstanbul 🌍'));
  final response = await request.close();
  check(response.headers.contentType?.charset == 'utf-8', 'response charset');
  check(response.headers.value('x-lab') == 'echo', 'response header');
  final body = await utf8.decoder.bind(response).join();
  check(body == 'Alındı: İstanbul 🌍', 'response Unicode');
  return classify(response.statusCode);
}

Future<void> serve(HttpRequest request) async {
  final body = await utf8.decoder.bind(request).join();
  check(request.method == 'POST', 'request method');
  check(request.headers.contentType?.mimeType == 'text/plain', 'request type');
  check(request.headers.contentType?.charset == 'utf-8', 'request charset');
  check(request.headers.value('x-lab') == 'native', 'request header');
  check(body == 'İstanbul 🌍', 'request Unicode');
  request.response.statusCode = switch (request.uri.path) {
    '/missing' => HttpStatus.notFound,
    '/broken' => HttpStatus.internalServerError,
    _ => HttpStatus.ok,
  };
  request.response.headers.contentType = ContentType(
    'text',
    'plain',
    charset: 'utf-8',
  );
  request.response.headers.set('x-lab', 'echo');
  request.response.add(utf8.encode('Alındı: $body'));
  await request.response.close();
}

Future<void> main() async {
  final addresses = await InternetAddress.lookup(
    'localhost',
    type: InternetAddressType.IPv4,
  );
  check(
    addresses.isNotEmpty && addresses.every((address) => address.isLoopback),
    'localhost resolver',
  );
  print('PASS: localhost IPv4 resolver (not public DNS)');
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final port = server.port;
  final subscription = server.listen(serve);
  final client = HttpClient()..findProxy = (_) => 'DIRECT';
  try {
    for (final entry in {
      '/ok': 'success',
      '/missing': 'client-error',
      '/broken': 'server-error',
    }.entries) {
      final result = await exchange(
        client,
        Uri.http('127.0.0.1:$port', entry.key),
      );
      check(result == entry.value, 'HTTP classification ${entry.key}');
    }
    print('PASS: HTTP 200/404/500 method headers UTF8 body');
  } finally {
    client.close(force: true);
    await server.close(force: true);
    await subscription.cancel();
  }
  final closedClient = HttpClient()..findProxy = (_) => 'DIRECT';
  try {
    await closedClient.getUrl(Uri.http('127.0.0.1:$port', '/'));
    throw StateError('closed port accepted');
  } on SocketException {
    print('PASS: SocketException has no HTTP status');
  } finally {
    closedClient.close(force: true);
  }
  final serverContext = SecurityContext()
    ..useCertificateChain('test-cert.pem')
    ..usePrivateKey('test-key.pem');
  final secure = await HttpServer.bindSecure(
    InternetAddress.loopbackIPv4,
    0,
    serverContext,
  );
  final secureSubscription = secure.listen(serve);
  Future<void> attempt(String host, bool trust, bool expectedSuccess) async {
    final context = SecurityContext(withTrustedRoots: false);
    if (trust) context.setTrustedCertificates('test-cert.pem');
    final tlsClient = HttpClient(context: context)..findProxy = (_) => 'DIRECT';
    try {
      final result = await exchange(
        tlsClient,
        Uri.https('$host:${secure.port}', '/ok'),
      );
      check(
        expectedSuccess && result == 'success',
        'TLS unexpectedly accepted',
      );
    } on HandshakeException {
      check(!expectedSuccess, 'TLS unexpectedly rejected');
    } finally {
      tlsClient.close(force: true);
    }
  }

  try {
    await attempt('localhost', false, false);
    print('PASS: TLS untrusted certificate rejected');
    await attempt('localhost', true, true);
    print('PASS: TLS trusted localhost SAN accepted');
    await attempt('127.0.0.1', true, false);
    print('PASS: TLS hostname mismatch rejected');
  } finally {
    await secure.close(force: true);
    await secureSubscription.cancel();
  }
  print('PASS: clients servers subscriptions cleaned');
}
