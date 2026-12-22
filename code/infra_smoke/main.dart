import 'dart:convert';
import 'dart:io';

// Yalnız hazırlık doğrulaması; öğrenci modülü değildir.
void main() {
  stdout.encoding = utf8;
  stdout.writeln('Ad:');
  final name = stdin.readLineSync(encoding: utf8);
  if (name == null || name.trim().isEmpty) {
    stdout.writeln('Girdi boş; işlem yapılmadı.');
    return;
  }
  stdout.writeln('Merhaba, ${name.trim()}!');
}
