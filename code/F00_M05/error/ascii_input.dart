import 'dart:convert';
import 'dart:io';

void main() {
  stdout.encoding = utf8;
  stdout.write('Metin: ');
  print(stdin.readLineSync(encoding: ascii));
}
