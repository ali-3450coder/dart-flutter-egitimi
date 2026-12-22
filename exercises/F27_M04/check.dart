import 'dart:io';

import 'decision.dart';

void main() {
  if (!canExplain(true, true) ||
      canExplain(true, false) ||
      canExplain(false, true) ||
      canExplain(false, false)) {
    print('Açıklama sınırı başarısız.');
    exitCode = 1;
    return;
  }
  print('Açıklama sınırı geçti.');
}
