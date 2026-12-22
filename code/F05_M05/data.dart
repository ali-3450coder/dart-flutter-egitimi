import 'dart:convert';

Map<String, Object> readProfile(String text) {
  final Object? value = jsonDecode(text);
  if (value is! Map<String, dynamic>) {
    throw FormatException('JSON kökü nesne olmalı');
  }
  if (value.length != 2 ||
      !value.containsKey('name') ||
      !value.containsKey('age')) {
    throw FormatException('Yalnız name ve age gerekli');
  }
  final name = value['name'];
  final age = value['age'];
  if (name is! String || name.trim().isEmpty) {
    throw FormatException('name boş olmayan String olmalı');
  }
  if (age is! int || age < 0 || age > 150) {
    throw FormatException('age 0..150 int olmalı');
  }
  return {'name': name, 'age': age};
}

enum CsvState { start, plain, quoted, closed }

List<List<String>> parseCsv(String text) {
  if (text.length > 4096) {
    throw FormatException('CSV 4096 kod birimini aşamaz');
  }
  if (text.isEmpty) return [];
  final rows = <List<String>>[];
  var row = <String>[];
  var field = '';
  var state = CsvState.start;

  void endField() {
    row.add(field);
    field = '';
    state = CsvState.start;
  }

  void endRow() {
    endField();
    rows.add(row);
    row = <String>[];
  }

  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (char == '\r' && (i + 1 == text.length || text[i + 1] != '\n')) {
      throw FormatException('Tek CR kabul edilmez');
    }
    if (state == CsvState.quoted) {
      if (char == '"') {
        state = CsvState.closed;
      } else {
        field += char;
      }
      continue;
    }
    if (char == ',') {
      endField();
    } else if (char == '\r' || char == '\n') {
      if (char == '\r') i++;
      endRow();
    } else if (char == '"') {
      if (state == CsvState.start) {
        state = CsvState.quoted;
      } else if (state == CsvState.closed) {
        field += '"';
        state = CsvState.quoted;
      } else {
        throw FormatException('Tırnak alan başında olmalı');
      }
    } else {
      if (state == CsvState.closed) {
        throw FormatException('Kapanan tırnaktan sonra ayraç gerekli');
      }
      field += char;
      state = CsvState.plain;
    }
  }
  if (state == CsvState.quoted) {
    throw FormatException('Kapanmamış tırnak');
  }
  if (!text.endsWith('\n') || state != CsvState.start || row.isNotEmpty) {
    endRow();
  }
  return rows;
}

void main() {
  final profile = readProfile('{"name":"Çağrı 😀","age":21}');
  print(jsonEncode(profile));
  final rows = parseCsv('name,note\r\n"Çağrı","a,b; ""selam""\nson"\r\n');
  print('Kayıt: ${rows.length}; ikinci alan: ${jsonEncode(rows[1][1])}');
}
