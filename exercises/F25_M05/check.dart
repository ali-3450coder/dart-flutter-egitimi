import 'dart:io';

import 'conflict.dart';

void main() {
  if (hasConflict(1, null) ||
      hasConflict(1, 1) ||
      !hasConflict(1, 2) ||
      !hasConflict(2, 1) ||
      !hasConflict(4, 5)) {
    print('Sürüm kararı başarısız.');
    exitCode = 1;
    return;
  }
  print('Sürüm kararı geçti.');
}
