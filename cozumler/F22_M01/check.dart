import 'dart:io';

import 'budget.dart';

void main() {
  if (!fitsContext(12, 8, 4) ||
      fitsContext(12, 9, 4) ||
      fitsContext(12, -1, 4) ||
      fitsContext(0, 0, 0) ||
      fitsContext(12, 0, 13) ||
      fitsContext(12, 1, -1) ||
      !fitsContext(12, 0, 12)) {
    print('Bütçe testi başarısız.');
    exitCode = 1;
    return;
  }
  print('Bütçe testi geçti.');
}
