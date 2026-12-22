import 'dart:convert';
import 'dart:io';

void main() {
  stdout.encoding = utf8;
  stdout.write('Şehir: ');
  print(stdin.readLineSync(encoding: utf8));
  stdout.write('İlçe: ');
  print(stdin.readLineSync(encoding: utf8));
}
