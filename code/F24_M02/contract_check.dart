import 'dart:convert';
import 'dart:io';

import 'validator.dart';

void main() {
  final document = jsonDecode(File('openapi.json').readAsStringSync()) as Map;
  final get = document['paths']['/items']['get'] as Map;
  final parameter = (get['parameters'] as List).single as Map;
  final schema = parameter['schema'] as Map;
  final min = schema['minimum'] as int;
  final max = schema['maximum'] as int;
  final responses = get['responses'] as Map;
  if (document['openapi'] != '3.1.0' ||
      parameter['name'] != 'limit' ||
      parameter['in'] != 'query' ||
      parameter['required'] != true ||
      schema['type'] != 'integer' ||
      !responses.containsKey('200') ||
      !responses.containsKey('400')) {
    throw StateError('Yerel sözleşme yapısı uyuşmadı.');
  }
  if (readLimit(Uri.parse('/items?limit=$min')) != min ||
      readLimit(Uri.parse('/items?limit=$max')) != max ||
      readLimit(Uri.parse('/items?limit=${min - 1}')) != null ||
      readLimit(Uri.parse('/items?limit=${max + 1}')) != null ||
      readLimit(Uri.parse('/items?limit=abc')) != null ||
      readLimit(Uri.parse('/items?limit=0x10')) != null ||
      readLimit(Uri.parse('/items?limit=1.0')) != null) {
    throw StateError('Doğrulama sınırları sözleşmeyle uyuşmadı.');
  }
  print('Yerel parametre sözleşmesi doğrulandı.');
}
