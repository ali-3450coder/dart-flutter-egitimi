import 'dart:convert';
import 'dart:io';

int parseLevel(String input) {
  final value = int.tryParse(input.trim());
  if (value == null) {
    throw FormatException('Tam sayı bekleniyor', input);
  }
  if (value < 0 || value > 100) {
    throw RangeError.range(value, 0, 100, 'level');
  }
  return value;
}

int loadLevel(File file) {
  return parseLevel(utf8.decode(file.readAsBytesSync()));
}
