import 'dart:io';

import 'display.dart';

void main() {
  if (!canShow('fresh') ||
      !canShow('stale') ||
      canShow('wrong-chain') ||
      canShow('orphaned') ||
      canShow('invalid-time') ||
      canShow('unknown')) {
    print('Görünüm kararı başarısız.');
    exitCode = 1;
    return;
  }
  print('Görünüm kararı geçti.');
}
