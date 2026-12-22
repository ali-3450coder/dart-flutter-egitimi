import 'dart:convert';

({String title, int pages}) parseDraft(String body) {
  final Object? decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic> ||
      decoded.length != 2 ||
      !decoded.containsKey('title') ||
      !decoded.containsKey('pages')) {
    throw const FormatException('Taslak şeması geçersiz.');
  }
  final Object? title = decoded['title'];
  final Object? pages = decoded['pages'];
  if (title is! String || pages is! int) {
    throw const FormatException('Alan türleri geçersiz.');
  }
  if (title.trim().isEmpty || pages < 1 || pages > 20) {
    throw const FormatException('Taslak iş kuralına uymuyor.');
  }
  return (title: title.trim(), pages: pages);
}

void main() {
  final draft = parseDraft('{"title":" Rapor ","pages":3}');
  print('${draft.title}, ${draft.pages} sayfa');
}
