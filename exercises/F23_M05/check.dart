import 'dart:io';

import 'display.dart';

void main() {
  if (!mayDisplay('a', 'a', 0) ||
      !mayDisplay('b', 'b', 7) ||
      mayDisplay('a', 'b', 7) ||
      mayDisplay('b', 'a', 7) ||
      mayDisplay('a', 'a', -1)) {
    print('Gösterim kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Gösterim kontrolü geçti.');
}
