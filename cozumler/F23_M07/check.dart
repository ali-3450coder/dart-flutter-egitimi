import 'dart:io';

import 'approval.dart';

void main() {
  if (!mayContinue('a', 'a', true) ||
      !mayContinue('b', 'b', true) ||
      mayContinue('a', 'a', false) ||
      mayContinue('a', 'b', true) ||
      mayContinue('', '', true)) {
    print('Taslak kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Taslak kontrolü geçti.');
}
