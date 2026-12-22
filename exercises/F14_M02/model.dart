import 'dart:convert';

// Hata girdiyi veya key adını taşımıyor: yalnız sabit yol ve güvenli kod.
final class DataIssue implements Exception {
  const DataIssue(this.path, this.code);
  final String path;
  final String code;
  @override
  String toString() => 'DataIssue($path, $code)';
}

Never fail(String path, String code) => throw DataIssue(path, code);

final class Note {
  Note._(this.id, this.title, this.price, this.note, List<String> tags)
    : tags = List.unmodifiable(tags);
  final int id;
  final String title;
  final num price;
  final String? note;
  final List<String> tags;
}

final class NoteDto {
  NoteDto._(this.id, this.title, this.price, this.note, List<String> tags)
    : tags = List.unmodifiable(tags);
  final int id;
  final String title;
  final num price;
  final String? note;
  final List<String> tags;

  static NoteDto fromJson(Object? value) {
    if (value is! Map<String, dynamic>) fail(r'$', 'object_required');
    const allowed = {'id', 'title', 'price', 'note', 'tags'};
    if (value.keys.any((key) => !allowed.contains(key))) {
      fail(r'$', 'unknown_field');
    }
    for (final key in ['id', 'title', 'price']) {
      if (!value.containsKey(key)) fail('\$.$key', 'missing');
    }
    final id = value['id'];
    if (id is! int || id < 1 || id > 1000000) {
      fail(r'$.id', 'positive_int_required');
    }
    final title = value['title'];
    if (title is! String || title.trim().isEmpty || title.length > 80) {
      fail(r'$.title', 'nonblank_string_max80');
    }
    final price = value['price'];
    if (price is! num || !price.isFinite || price < 0 || price > 1000000) {
      fail(r'$.price', 'finite_number_range');
    }
    final note = value['note'];
    if (note != null && (note is! String || note.length > 120)) {
      fail(r'$.note', 'nullable_string_max120');
    }
    final rawTags = value.containsKey('tags') ? value['tags'] : <Object?>[];
    if (rawTags is! List || rawTags.length > 5) {
      fail(r'$.tags', 'list_max5');
    }
    final tags = <String>[];
    for (var index = 0; index < rawTags.length; index++) {
      final tag = rawTags[index];
      if (tag is! String || tag.trim().isEmpty || tag.length > 20) {
        fail('\$.tags[$index]', 'nonblank_string_max20');
      }
      tags.add(tag);
    }
    return NoteDto._(id, title, price, note, tags);
  }

  Note mapDomain() => Note._(
    id,
    title, // TODO: Domain başlığını sözleşmedeki gibi normalize et.
    price,
    note?.trim(),
    tags.map((tag) => tag.trim()).toList(),
  );
}

Note decodeNote(String source) {
  // Bu sınır kod birimi sınırıdır; ağdaki byte/stream sınırının yerine geçmez.
  if (source.length > 4096) fail(r'$', 'text_too_long');
  final Object? value;
  try {
    value = jsonDecode(source);
  } on FormatException {
    // FormatException.toString() kaynağı içerebilir; dışarı taşımıyoruz.
    fail(r'$', 'invalid_json');
  }
  return NoteDto.fromJson(value).mapDomain();
}
