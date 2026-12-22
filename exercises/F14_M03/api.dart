import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'model.dart';

final class ApiFault implements Exception {
  const ApiFault(this.status, this.code, [this.path = r'$']);
  final int status;
  final String code;
  final String path;
}

Future<List<int>> readBody(Stream<List<int>> stream, int limit) async {
  final bytes = <int>[];
  var overflow = false;
  // Limit aşılınca saklama durur; sonlu fixture gövdesinin kalanı tüketilir.
  await for (final chunk in stream.timeout(const Duration(seconds: 2))) {
    if (!overflow && bytes.length + chunk.length <= limit) {
      bytes.addAll(chunk);
    } else {
      overflow = true;
    }
  }
  if (overflow) throw const ApiFault(413, 'body_too_large');
  return bytes;
}

Map<String, Object?> noteJson(Note note) => {
  'id': note.id,
  'title': note.title,
  'price': note.price,
  'note': note.note,
  'tags': note.tags,
};

Future<void> sendJson(HttpResponse response, int status, Object body) async {
  response.statusCode = status;
  response.headers.contentType = ContentType(
    'application',
    'json',
    charset: 'utf-8',
  );
  response.headers.set('x-api-version', '1');
  response.add(utf8.encode(jsonEncode(body)));
  await response.close();
}

Future<void> handle(HttpRequest request) async {
  try {
    final bytes = await readBody(request, 1024);
    if (request.uri.path != '/notes') throw const ApiFault(404, 'not_found');
    if (request.method != 'POST') {
      // TODO: İzin verilen yöntemi Allow başlığıyla belirt.
      throw const ApiFault(405, 'method_not_allowed');
    }
    final query = request.uri.queryParametersAll;
    if (query.length != 1 ||
        query['mode']?.length != 1 ||
        query['mode']?.single != 'preview') {
      throw const ApiFault(400, 'invalid_query');
    }
    if (request.headers.value('x-api-version') != '1') {
      throw const ApiFault(400, 'invalid_version');
    }
    final type = request.headers.contentType;
    if (type?.mimeType != 'application/json' ||
        (type?.charset != null && type?.charset != 'utf-8')) {
      throw const ApiFault(415, 'unsupported_media_type');
    }
    final String source;
    try {
      source = utf8.decode(bytes, allowMalformed: false);
    } on FormatException {
      throw const ApiFault(400, 'invalid_utf8');
    }
    final Note note;
    try {
      note = decodeNote(source);
    } on DataIssue catch (error) {
      throw ApiFault(400, error.code, error.path);
    }
    await sendJson(request.response, 201, {'data': noteJson(note)});
  } on ApiFault catch (error) {
    await sendJson(request.response, error.status, {
      'error': {'code': error.code, 'path': error.path},
    });
  } on TimeoutException {
    request.response.persistentConnection = false;
    await sendJson(request.response, 408, {
      'error': {'code': 'body_idle_timeout', 'path': r'$'},
    });
  }
}

// Handler future'larını sahiplenir; listener callback'indeki hatayı kaybetmez.
final class LocalApi {
  LocalApi._(this.server);
  final HttpServer server;
  final Set<Future<void>> pending = {};
  final List<Object> failures = [];
  late final StreamSubscription<HttpRequest> subscription;
  int get port => server.port;

  static Future<LocalApi> start() async {
    final api = LocalApi._(
      await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
    );
    api.subscription = api.server.listen((request) {
      late Future<void> task;
      task = handle(request)
          .catchError((Object error) {
            api.failures.add(error);
          })
          .whenComplete(() => api.pending.remove(task));
      api.pending.add(task);
    }, onError: (Object error) => api.failures.add(error));
    return api;
  }

  Future<void> close() async {
    await server.close(force: true);
    await subscription.cancel();
    await Future.wait(pending.toList());
    if (failures.isNotEmpty) throw StateError('local handler failed');
  }
}

Note parseCreated(int status, String? mimeType, String? version, String body) {
  if (status != 201 || mimeType != 'application/json' || version != '1') {
    throw const ApiFault(502, 'response_contract');
  }
  final Object? envelope;
  try {
    envelope = jsonDecode(body);
  } on FormatException {
    throw const ApiFault(502, 'response_json');
  }
  if (envelope is! Map<String, dynamic> ||
      envelope.length != 1 ||
      !envelope.containsKey('data')) {
    throw const ApiFault(502, 'response_envelope');
  }
  return NoteDto.fromJson(envelope['data']).mapDomain();
}
