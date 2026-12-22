import 'dart:io';

import 'title.dart';

void main() {
  if (!validTitle(' Türkçe ') ||
      !validTitle('x' * 80) ||
      validTitle(' ') ||
      validTitle('x' * 81)) {
    print('Başlık sözleşmesi başarısız.');
    exitCode = 1;
    return;
  }
  print('Başlık sözleşmesi geçti.');
}
