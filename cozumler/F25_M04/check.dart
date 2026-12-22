import 'dart:io';

import 'layout.dart';

void main() {
  if (useTwoColumns(360) ||
      useTwoColumns(599.5) ||
      !useTwoColumns(600) ||
      !useTwoColumns(900)) {
    print('Yerleşim sınırı başarısız.');
    exitCode = 1;
    return;
  }
  print('Yerleşim sınırı doğrulandı.');
}
