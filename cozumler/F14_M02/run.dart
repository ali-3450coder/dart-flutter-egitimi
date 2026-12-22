import 'dart:convert';

import 'model.dart';

void check(bool value, String label) {
  if (!value) throw StateError(label);
}

void rejected(String source, String path, String code) {
  try {
    decodeNote(source);
    throw StateError('accepted invalid input');
  } on DataIssue catch (error) {
    check(error.path == path && error.code == code, 'error path/code');
    check(!error.toString().contains('SECRET'), 'secret leaked');
  }
}

Map<String, Object?> valid() => {'id': 7, 'title': ' İzmir 🌍 ', 'price': 12};

void main() {
  final dto = NoteDto.fromJson(valid());
  final domain = dto.mapDomain();
  check(
    dto.title == ' İzmir 🌍 ' && domain.title == 'İzmir 🌍',
    'mapping trim',
  );
  check(
    domain.id == 7 && domain.price is int && domain.price == 12,
    'numeric representation',
  );
  check(domain.note == null && domain.tags.isEmpty, 'optional defaults');
  final explicit = decodeNote(
    '{"id":1,"title":"A","price":2.5,"note":null,"tags":[" x "]}',
  );
  check(
    explicit.price is double &&
        explicit.price == 2.5 &&
        explicit.note == null &&
        explicit.tags.single == 'x',
    'optional null and double',
  );
  final withNote = decodeNote(
    '{"id":1,"title":"A","price":0,"note":" açıklama "}',
  );
  check(withNote.note == 'açıklama', 'optional text');
  final mutableTags = <String>['a'];
  final data = valid()..['tags'] = mutableTags;
  final isolatedDto = NoteDto.fromJson(data);
  final isolated = isolatedDto.mapDomain();
  mutableTags[0] = 'changed';
  data['title'] = 'changed';
  check(
    isolated.tags.single == 'a' && isolated.title == 'İzmir 🌍',
    'defensive copy',
  );
  for (final tags in [isolatedDto.tags, isolated.tags]) {
    try {
      tags.add('forbidden');
      throw StateError('mutable collection');
    } on UnsupportedError {
      // Beklenen: DTO ve domain koleksiyonları dışarıdan değiştirilemez.
    }
  }
  print('PASS: DTO domain Unicode trim numbers defaults immutable copies');
  rejected('{SECRET', r'$', 'invalid_json');
  for (final source in ['[]', 'null', 'true', '3', '"SECRET"']) {
    rejected(source, r'$', 'object_required');
  }
  for (final key in ['id', 'title', 'price']) {
    final data = valid()..remove(key);
    rejected(jsonEncode(data), '\$.$key', 'missing');
  }
  for (final id in [null, true, '7', 1.0, 0, -1, 1000001]) {
    rejected(
      jsonEncode(valid()..['id'] = id),
      r'$.id',
      'positive_int_required',
    );
  }
  for (final title in [null, 3, '', '   ', 'x' * 81]) {
    rejected(
      jsonEncode(valid()..['title'] = title),
      r'$.title',
      'nonblank_string_max80',
    );
  }
  for (final price in [null, true, '3', -1, 1000001]) {
    rejected(
      jsonEncode(valid()..['price'] = price),
      r'$.price',
      'finite_number_range',
    );
  }
  rejected(
    '{"id":1,"title":"A","price":1e400}',
    r'$.price',
    'finite_number_range',
  );
  for (final price in [double.nan, double.infinity, double.negativeInfinity]) {
    try {
      NoteDto.fromJson(valid()..['price'] = price);
      throw StateError('nonfinite accepted');
    } on DataIssue catch (error) {
      check(error.path == r'$.price', 'nonfinite path');
    }
  }
  for (final note in [false, 2, 'x' * 121]) {
    rejected(
      jsonEncode(valid()..['note'] = note),
      r'$.note',
      'nullable_string_max120',
    );
  }
  for (final tags in [null, 'a', List.filled(6, 'a')]) {
    rejected(jsonEncode(valid()..['tags'] = tags), r'$.tags', 'list_max5');
  }
  for (final tag in [null, 2, '', ' ', 'x' * 21]) {
    rejected(
      jsonEncode(valid()..['tags'] = ['a', tag]),
      r'$.tags[1]',
      'nonblank_string_max20',
    );
  }
  rejected(jsonEncode(valid()..['SECRET'] = 'SECRET'), r'$', 'unknown_field');
  final small = jsonEncode(valid());
  check(decodeNote(small.padRight(4096)).id == 7, 'exact text limit');
  rejected(' ' * 4097, r'$', 'text_too_long');
  final boundary = decodeNote(
    jsonEncode({
      'id': 1000000,
      'title': 'x' * 80,
      'price': 1000000,
      'note': 'x' * 120,
      'tags': List.filled(5, 'x' * 20),
    }),
  );
  check(
    boundary.id == 1000000 && boundary.tags.length == 5,
    'inclusive limits',
  );
  print(
    'PASS: root missing null type integer finite ranges paths unknown bounds',
  );
  print('PASS: safe errors omit source values and unknown keys');
}
