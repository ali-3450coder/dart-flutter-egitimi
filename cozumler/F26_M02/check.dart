import 'dart:io';

import 'bounds.dart';

void main() {
  if (!withinBounds(1024, 5) ||
      !withinBounds(1, 1) ||
      withinBounds(0, 1) ||
      withinBounds(1, 0) ||
      withinBounds(1025, 1) ||
      withinBounds(1, 6)) {
    print('Aktarım kotası başarısız.');
    exitCode = 1;
    return;
  }
  print('Aktarım kotası doğrulandı.');
}
