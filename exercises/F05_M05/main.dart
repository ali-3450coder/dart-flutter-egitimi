import 'dart:convert';

void main() {
  const bytes = [0xc3, 0x28];
  // Görev: kayıplı kabul yerine bozuk UTF-8'i reddet ve hatayı raporla.
  final text = utf8.decode(bytes, allowMalformed: true);
  print(text);
}
