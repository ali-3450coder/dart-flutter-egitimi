import 'dart:async';
import 'dart:convert';
import 'dart:io';

Future<List<int>> readBody(Stream<List<int>> stream) async {
  final bytes = <int>[];
  await for (final chunk in stream) {
    if (bytes.length + chunk.length > 256) {
      throw const FormatException('response_limit');
    }
    bytes.addAll(chunk);
  }
  return bytes;
}

class CacheFailure implements Exception {
  final String reason;
  const CacheFailure(this.reason);
}

class Entry {
  final String data;
  final String etag;
  final String policy;
  final int validated;
  const Entry(this.data, this.etag, this.policy, this.validated);
}

class View {
  final String data;
  final String source;
  final bool stale;
  const View(this.data, this.source, {this.stale = false});
}

class AppCache {
  final Uri endpoint;
  final int Function() now;
  final entries = <String, Entry>{};
  String? user;
  String? token;
  int generation = 0;
  AppCache(this.endpoint, this.now);

  void session(String? user, String? token) {
    generation++;
    entries.clear();
    this.user = user;
    this.token = token;
  }

  // Güvenli başlangıç: taze kayıt bile ağa sorulur, fresh optimizasyonu eksik.
  bool canUseFresh(Entry entry) => false;

  void ensureCurrent(int started) {
    if (started != generation) throw const CacheFailure('session_changed');
  }

  Future<View> read() async {
    if (user == null || token == null) throw const CacheFailure('signed_out');
    final started = generation;
    final requestedToken = token;
    final key = '$user|$endpoint';
    final old = entries[key];
    if (old != null && canUseFresh(old)) return View(old.data, 'fresh');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    try {
      final request = await client
          .getUrl(endpoint)
          .timeout(const Duration(seconds: 2));
      request.followRedirects = false;
      request.headers.set('Authorization', 'Bearer $requestedToken');
      if (old != null) request.headers.set('If-None-Match', old.etag);
      final response = await request.close().timeout(
        const Duration(seconds: 2),
      );
      ensureCurrent(started);
      if (response.statusCode == 401 || response.statusCode == 403) {
        generation++;
        entries.clear();
        throw CacheFailure('http_${response.statusCode}');
      }
      if (response.statusCode != 200 && response.statusCode != 304) {
        throw CacheFailure('http_${response.statusCode}');
      }
      final bytes = await readBody(response)
          .timeout(const Duration(seconds: 2));
      ensureCurrent(started);
      if (response.statusCode == 304 && old == null) {
        throw const CacheFailure('304_without_entry');
      }
      final etag = response.headers.value('ETag');
      if (etag == null || (response.statusCode == 304 && etag != old!.etag)) {
        throw const CacheFailure('invalid_validator');
      }
      final data = response.statusCode == 304 ? old!.data : utf8.decode(bytes);
      final policy = response.headers.value('Cache-Control') ?? '';
      if (policy == 'private, max-age=10' || policy == 'private, no-cache') {
        entries[key] = Entry(data, etag, policy, now());
      } else {
        entries.remove(key);
      }
      return View(data, response.statusCode == 304 ? 'validated' : 'network');
    } on IOException {
      return offline(old, started);
    } on TimeoutException {
      return offline(old, started);
    } finally {
      client.close(force: true);
    }
  }

  View offline(Entry? old, int started) {
    ensureCurrent(started);
    if (old == null ||
        old.policy != 'private, max-age=10' ||
        now() - old.validated > 30)
      throw const CacheFailure('offline_unavailable');
    return View(old.data, 'offline', stale: true);
  }
}
