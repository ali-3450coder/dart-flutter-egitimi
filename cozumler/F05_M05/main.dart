import 'dart:convert';
import 'dart:io';

import '../../code/F05_M05/data.dart';
import '../../code/F05_M05/lab.dart';

Map<String, Object> importRow(String text) {
  final rows = parseCsv(text);
  if (rows.length != 2 ||
      rows[0].length != 2 ||
      rows[0][0] != 'name' ||
      rows[0][1] != 'age' ||
      rows[1].length != 2) {
    throw FormatException('Bir başlık ve bir veri kaydı gerekli');
  }
  final rawAge = rows[1][1];
  if (!RegExp(r'^(0|[1-9][0-9]{0,2})$').hasMatch(rawAge)) {
    throw FormatException('age kanonik ondalık olmalı');
  }
  return readProfile(
    jsonEncode({'name': rows[1][0], 'age': int.parse(rawAge)}),
  );
}

void main() {
  final profile = importRow('name,age\r\n"Çağrı, 😀",21\r\n');
  final root = newLab();
  try {
    final file = File('${root.path}${Platform.pathSeparator}profile.json');
    file.writeAsStringSync(jsonEncode(profile), encoding: utf8);
    final restored = readProfile(file.readAsStringSync(encoding: utf8));
    print(jsonEncode(restored));
  } finally {
    removeLab(root);
  }
}
