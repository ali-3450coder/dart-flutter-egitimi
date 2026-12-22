import 'dart:convert';
import 'dart:io';

const countKeys = ['accepted', 'rejected', 'matched'];
const levelKeys = ['info', 'warning', 'error'];

class Summary {
  const Summary(this.counts, this.levels);

  final Map<String, int> counts;
  final Map<String, int> levels;

  factory Summary.decode(String body) {
    final value = jsonDecode(body);
    if (value is! Map<String, dynamic> || value.length != 4) {
      throw const FormatException('Invalid summary');
    }
    final counts = _counts(value, countKeys);
    final levels = value['levels'];
    if (levels is! Map<String, dynamic> || levels.length != 3) {
      throw const FormatException('Invalid levels');
    }
    final byLevel = _counts(levels, levelKeys);
    if (counts['accepted']! + counts['rejected']! > 100000 ||
        counts['matched']! > counts['accepted']! ||
        byLevel.values.reduce((sum, count) => sum + count) !=
            counts['matched']) {
      throw const FormatException('Inconsistent summary');
    }
    return Summary(counts, byLevel);
  }

  static Map<String, int> _counts(
    Map<String, dynamic> source,
    List<String> keys,
  ) {
    final result = <String, int>{};
    for (final key in keys) {
      final value = source[key];
      if (value is! int || value < 0 || value > 100000) {
        throw const FormatException('Invalid count');
      }
      result[key] = value;
    }
    return Map.unmodifiable(result);
  }
}

Future<Summary> fetchSummary(Uri uri) async {
  if (uri.scheme != 'http' ||
      uri.host != '127.0.0.1' ||
      !RegExp(r'^/summaries/[0-9a-f]{64}$').hasMatch(uri.path) ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment) {
    throw const FormatException('Invalid local endpoint');
  }
  const timeout = Duration(seconds: 5);
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    return await (() async {
      final request = await client.getUrl(uri);
      request.followRedirects = false;
      request.headers.set('X-Demo-Role', 'reviewer');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw const FormatException('Summary unavailable');
      }
      final bytes = <int>[];
      await for (final chunk in response) {
        if (chunk.length > 512 - bytes.length) {
          throw const FormatException('Summary too large');
        }
        bytes.addAll(chunk);
      }
      return Summary.decode(utf8.decode(bytes));
    })().timeout(timeout);
  } finally {
    client.close(force: true);
  }
}
