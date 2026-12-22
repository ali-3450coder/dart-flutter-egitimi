import 'dart:io';

import 'window.dart';

void main() {
  if (!withinWindow(8, 10, 2) ||
      !withinWindow(12, 10, 2) ||
      !withinWindow(10, 10, 0) ||
      withinWindow(7, 10, 2) ||
      withinWindow(13, 10, 2) ||
      withinWindow(10, 10, -1)) {
    print('Zaman penceresi başarısız.');
    exitCode = 1;
    return;
  }
  print('Zaman penceresi geçti.');
}
