import 'dart:convert';

String parseLabel(String body) {
  final Object? decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic> ||
      decoded.length != 1 ||
      !decoded.containsKey('label')) {
    throw const FormatException('Etiket şeması geçersiz.');
  }
  final Object? label = decoded['label'];
  if (label is! String) {
    throw const FormatException('Etiket metin olmalı.');
  }
  final normalized = label.trim();
  if (normalized.isEmpty) {
    throw const FormatException('Etiket boş olamaz.');
  }
  return normalized;
}
