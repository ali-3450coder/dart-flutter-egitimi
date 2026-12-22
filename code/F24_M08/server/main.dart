import 'dart:io';

import 'policy.dart';

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  print('READY ${server.port}');
  await for (final request in server) {
    final response = request.response;
    final values = request.headers['x-request-id'];
    final id = readRequestId(values?.length == 1 ? values!.single : null);
    if (request.uri.path != '/health' || request.method != 'GET') {
      response.statusCode = HttpStatus.notFound;
    } else if (id == null) {
      response.statusCode = HttpStatus.badRequest;
    } else {
      response.headers.set('x-request-id', id);
      response.write('ready');
    }
    print('status=${response.statusCode} id=${id ?? 'invalid'}');
    await response.close();
  }
}
