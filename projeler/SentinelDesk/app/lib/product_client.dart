import 'dart:async';
import 'dart:convert';
import 'dart:io';

class ProductFailure implements Exception {
  const ProductFailure();
}

class IncompleteExplanation implements Exception {
  const IncompleteExplanation();
}

class ProductEvent {
  const ProductEvent(
    this.id,
    this.source,
    this.line,
    this.group,
    this.level,
    this.message,
    this.related,
  );
  final String id;
  final String source;
  final int line;
  final String group;
  final String level;
  final String message;
  final List<String> related;
}

class ProductSnapshot {
  const ProductSnapshot(this.events, this.title, this.sources);
  final List<ProductEvent> events;
  final String title;
  final List<String> sources;
}

final _eventId = RegExp(r'^evt_[0-9a-f]{64}$');
final _sourceId = RegExp(r'^src_[0-9a-f]{64}$');

List<ProductEvent> decodeEvents(Object? body) {
  if (body is! Map<String, dynamic> ||
      body['events'] is! List ||
      (body['events'] as List).length > 100) {
    throw const ProductFailure();
  }
  final result = <ProductEvent>[];
  for (final raw in body['events'] as List) {
    if (raw is! Map<String, dynamic> ||
        raw['id'] is! String ||
        !_eventId.hasMatch(raw['id'] as String) ||
        raw['source'] is! String ||
        !_sourceId.hasMatch(raw['source'] as String) ||
        raw['line'] is! int ||
        (raw['line'] as int) < 1 ||
        !{'api', 'worker'}.contains(raw['group']) ||
        !{'info', 'warning', 'error'}.contains(raw['level']) ||
        raw['message'] is! String ||
        (raw['message'] as String).length > 512 ||
        raw['related'] is! List) {
      throw const ProductFailure();
    }
    final related = raw['related'] as List;
    if (related.length > 100 ||
        related.any((v) => v is! String || !_eventId.hasMatch(v)))
      throw const ProductFailure();
    result.add(
      ProductEvent(
        raw['id'],
        raw['source'],
        raw['line'],
        raw['group'],
        raw['level'],
        raw['message'],
        List.unmodifiable(related.cast<String>()),
      ),
    );
  }
  final byId = {for (final event in result) event.id: event};
  if (byId.length != result.length) throw const ProductFailure();
  for (final event in result) {
    if (event.related.toSet().length != event.related.length ||
        event.related.any(
          (id) => id == event.id || byId[id]?.group != event.group,
        )) {
      throw const ProductFailure();
    }
  }
  return List.unmodifiable(result);
}

class ProductClient {
  ProductClient(this.base, this.token);
  final Uri base;
  final String token;
  static int activeClients = 0;

  void validate() {
    if (base.scheme != 'http' ||
        base.host != '127.0.0.1' ||
        !base.hasPort ||
        (base.path != '/' && base.path.isNotEmpty) ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(token))
      throw const ProductFailure();
  }

  Future<List<int>> read(HttpClient client, String path) async {
    final request = await client.getUrl(base.replace(path: path));
    request.followRedirects = false;
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    final response = await request.close();
    if (response.statusCode != 200) throw const ProductFailure();
    final bytes = <int>[];
    final limit = path == '/explanation' ? 16384 : 65536;
    await for (final chunk in response) {
      if (chunk.length > limit - bytes.length) throw const ProductFailure();
      bytes.addAll(chunk);
    }
    return bytes;
  }

  ({String title, List<String> sources}) explanation(
    List<int> bytes,
    Set<String> visible,
  ) {
    final text = utf8.decode(bytes);
    final lines = const LineSplitter().convert(text);
    if (!text.endsWith('\n') || lines.length > 16) throw const ProductFailure();
    String? title;
    List<String>? sources;
    for (final line in lines) {
      final raw = jsonDecode(line);
      if (raw is! Map<String, dynamic> || title != null)
        throw const ProductFailure();
      if (raw['type'] == 'delta') {
        if (raw.length != 2 ||
            raw['text'] is! String ||
            (raw['text'] as String).length > 256)
          throw const ProductFailure();
      } else if (raw['type'] == 'complete') {
        if (raw.length != 3 ||
            raw['title'] is! String ||
            (raw['title'] as String).trim().isEmpty ||
            (raw['title'] as String).length > 256 ||
            raw['sources'] is! List)
          throw const ProductFailure();
        final proposed = raw['sources'] as List;
        if (proposed.isEmpty ||
            proposed.length > 4 ||
            proposed.any((id) => id is! String || !visible.contains(id)) ||
            proposed.toSet().length != proposed.length)
          throw const ProductFailure();
        title = raw['title'];
        sources = List.unmodifiable(proposed.cast<String>());
      } else {
        throw const ProductFailure();
      }
    }
    if (title == null || sources == null) throw const IncompleteExplanation();
    return (title: title, sources: sources);
  }

  Future<ProductSnapshot> load() async {
    validate();
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    activeClients++;
    try {
      // Beş saniye bütün istekleri ve tek tekrarın tamamını kapsar; chunk başına sıfırlanmaz.
      return await (() async {
        final events = decodeEvents(
          jsonDecode(utf8.decode(await read(client, '/events'))),
        );
        for (var attempt = 0; attempt < 2; attempt++) {
          try {
            final result = explanation(
              await read(client, '/explanation'),
              events.map((e) => e.id).toSet(),
            );
            return ProductSnapshot(events, result.title, result.sources);
          } on IncompleteExplanation {
            if (attempt == 1) rethrow;
          } on HttpException {
            if (attempt == 1) rethrow;
          } on SocketException {
            if (attempt == 1) rethrow;
          }
        }
        throw const ProductFailure();
      })().timeout(const Duration(seconds: 5));
    } finally {
      client.close(force: true);
      activeClients--;
    }
  }
}
