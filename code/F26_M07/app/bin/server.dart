import 'dart:convert';
import 'dart:io';

import 'package:sentinel_desk_demo/policy.dart';

Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 0 : int.parse(args.single);
  final values = const LineSplitter()
      .convert(File('fixtures.jsonl').readAsStringSync())
      .map((line) => jsonDecode(line) as Map<String, dynamic>)
      .toList();
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  var warmup = true;
  print('READY ${server.port}');
  await for (final request in server) {
    final response = request.response;
    response.headers.contentType = ContentType.json;
    final session = request.headers['x-demo-session'];
    if (request.uri.path != '/events' || request.method != 'GET') {
      response.statusCode = 404;
    } else if (session == null ||
        session.length != 1 ||
        session.single != 'demo') {
      response.statusCode = 403;
    } else if (warmup) {
      warmup = false;
      response.statusCode = 503;
    } else {
      final records =
          values.where((row) => row['team'] == 'maintenance').toList()..sort(
            (a, b) => (a['minute'] as int).compareTo(b['minute'] as int),
          );
      final ids = records.map((row) => row['id'] as String).toList();
      final proposed = [ids.first];
      final sources = visibleSources(proposed, ids.toSet());
      response.write(
        jsonEncode({
          'title': 'Bakım olayı görüntülendi.',
          'events': ids,
          'sources': sources,
        }),
      );
    }
    print('event_read status=${response.statusCode}');
    await response.close();
  }
}
