import 'dart:convert';

List<String> parseTags(String body) {
  final Object? decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic> ||
      decoded.length != 1 ||
      !decoded.containsKey('tags')) {
    throw const FormatException('Etiket şeması geçersiz.');
  }
  final Object? tags = decoded['tags'];
  if (tags is! List || tags.isEmpty || tags.length > 5) {
    throw const FormatException('Etiket listesi geçersiz.');
  }
  final cleaned = <String>[];
  for (final tag in tags) {
    if (tag is! String || tag.trim().isEmpty) {
      throw const FormatException('Etiket türü geçersiz.');
    }
    cleaned.add(tag.trim());
  }
  return cleaned;
}

void main() {
  final tags = parseTags('{"tags":[" dart ", "flutter"]}');
  print(tags.join(', '));
}
