import 'dart:convert';

import 'data.dart';

void main() {
  try {
    utf8.decode([0xc3, 0x28], allowMalformed: false);
  } on FormatException catch (error) {
    print('UTF-8: ${error.message}');
  }
  try {
    readProfile('{"name":"a","age":"21"}');
  } on FormatException catch (error) {
    print('JSON: ${error.message}');
  }
  try {
    parseCsv('"kapanmadı');
  } on FormatException catch (error) {
    print('CSV: ${error.message}');
  }
}
