import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'api.dart';

void check(bool value, String label) {
  if (!value) throw StateError(label);
}

final class Reply {
  Reply(this.status, this.mime, this.version, this.allow, this.body);
  final int status;
  final String? mime;
  final String? version;
  final String? allow;
  final String body;
}

Future<Reply> call(
  HttpClient client,
  int port, {
  String method = 'POST',
  String path = '/notes',
  String query = 'mode=preview',
  String? version = '1',
  String type = 'application/json',
  List<int>? bytes,
}) async {
  final uri = Uri(
    scheme: 'http',
    host: '127.0.0.1',
    port: port,
    path: path,
    query: query,
  );
  final request = await client.openUrl(method, uri);
  if (version != null) request.headers.set('x-api-version', version);
  request.headers.set(HttpHeaders.contentTypeHeader, type);
  request.add(bytes ?? utf8.encode('{"id":7,"title":" İzmir 🌍 ","price":12}'));
  final response = await request.close();
  final body = utf8.decode(
    await readBody(response, 2048),
    allowMalformed: false,
  );
  check(
    response.headers.contentType?.charset == 'utf-8',
    'response UTF8 charset',
  );
  return Reply(
    response.statusCode,
    response.headers.contentType?.mimeType,
    response.headers.value('x-api-version'),
    response.headers.value(HttpHeaders.allowHeader),
    body,
  );
}

void error(Reply reply, int status, String code, [String path = r'$']) {
  check(reply.status == status, 'error status $code');
  check(
    reply.mime == 'application/json' && reply.version == '1',
    'error headers',
  );
  final Object? envelope = jsonDecode(reply.body);
  check(
    envelope is Map<String, dynamic> && envelope.length == 1,
    'error envelope',
  );
  if (envelope is! Map<String, dynamic>) throw StateError('error object');
  final detail = envelope['error'];
  check(
    detail is Map<String, dynamic> &&
        detail.length == 2 &&
        detail['code'] == code &&
        detail['path'] == path,
    'safe error body',
  );
  check(!reply.body.contains('SECRET'), 'secret body leak');
}

Future<void> suite() async {
  final api = await LocalApi.start();
  final port = api.port;
  final client = HttpClient()..findProxy = (_) => 'DIRECT';
  try {
    await (() async {
      final success = await call(client, port);
      final note = parseCreated(
        success.status,
        success.mime,
        success.version,
        success.body,
      );
      check(
        note.id == 7 &&
            note.title == 'İzmir 🌍' &&
            note.price == 12 &&
            note.tags.isEmpty,
        '201 DTO domain',
      );
      print(
        'PASS: real loopback request contract 201 envelope DTO domain Unicode',
      );
      error(await call(client, port, path: '/SECRET'), 404, 'not_found');
      final wrongMethod = await call(client, port, method: 'PUT');
      error(wrongMethod, 405, 'method_not_allowed');
      check(wrongMethod.allow == 'POST', '405 Allow POST');
      for (final query in [
        '',
        'mode=wrong',
        'mode=preview&mode=preview',
        'mode=preview&SECRET=SECRET',
      ]) {
        error(await call(client, port, query: query), 400, 'invalid_query');
      }
      error(await call(client, port, version: null), 400, 'invalid_version');
      error(
        await call(client, port, version: 'SECRET'),
        400,
        'invalid_version',
      );
      error(
        await call(client, port, type: 'text/plain'),
        415,
        'unsupported_media_type',
      );
      error(
        await call(client, port, type: 'application/json; charset=iso-8859-1'),
        415,
        'unsupported_media_type',
      );
      error(await call(client, port, bytes: [0xc3, 0x28]), 400, 'invalid_utf8');
      error(
        await call(client, port, bytes: utf8.encode('{SECRET')),
        400,
        'invalid_json',
      );
      error(
        await call(
          client,
          port,
          bytes: utf8.encode('{"id":7,"title":"A","price":-1}'),
        ),
        400,
        'finite_number_range',
        r'$.price',
      );
      error(
        await call(
          client,
          port,
          bytes: utf8.encode(
            '{"id":7,"title":"SECRET","price":2,"SECRET":"SECRET"}',
          ),
        ),
        400,
        'unknown_field',
      );
      print('PASS: 404 405 Allow query version 415 UTF8 JSON DTO safe errors');
      final small = '{"id":7,"title":"A","price":12}';
      final exact = await call(
        client,
        port,
        bytes: utf8.encode(small.padRight(1024)),
      );
      check(exact.status == 201, 'exact byte limit');
      error(
        await call(client, port, bytes: List.filled(1025, 32)),
        413,
        'body_too_large',
      );
      final after = await call(client, port);
      check(after.status == 201, 'after rejected request drain');
      for (final input in [
        (200, 'application/json', '1', success.body),
        (201, 'text/plain', '1', success.body),
        (201, 'application/json', '2', success.body),
        (201, 'application/json', '1', '{SECRET'),
        (201, 'application/json', '1', '{"data":{},"SECRET":1}'),
      ]) {
        try {
          parseCreated(input.$1, input.$2, input.$3, input.$4);
          throw StateError('bad response accepted');
        } on ApiFault {
          // İstemci zarfı/status/metadata sınırını da doğrular.
        }
      }
      print('PASS: exact1024 reject1025 drain then success response guards');
    })().timeout(const Duration(seconds: 20));
  } finally {
    client.close(force: true);
    await api.close();
  }
  print('PASS: handler futures observed client listener subscriptions cleaned');
}

Future<void> main() async {
  await suite();
}
