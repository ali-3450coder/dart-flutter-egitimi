import 'dart:io';

typedef Handler = Future<void> Function(HttpRequest request);

Handler getOnly(Handler next) {
  return (request) async {
    if (request.method != 'GET') {
      request.response.statusCode = HttpStatus.methodNotAllowed;
      request.response.headers.set('allow', 'GET');
      await request.response.close();
      return;
    }
    await next(request);
  };
}

Future<HttpServer> startServer(int port) async {
  RangeError.checkValueInInterval(port, 0, 65535, 'port');
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  server.listen(
    getOnly((request) async {
      final response = request.response;
      if (request.uri.path == '/health') {
        response.write('hazır');
      } else {
        response.statusCode = HttpStatus.notFound;
      }
      await response.close();
    }),
  );
  return server;
}
