import 'dart:io';

import 'retry.dart';

void main() {
  if (!mayRetry(1, 3, true) ||
      !mayRetry(2, 3, true) ||
      mayRetry(3, 3, true) ||
      mayRetry(1, 3, false) ||
      mayRetry(0, 3, true) ||
      mayRetry(1, 0, true)) {
    print('Yeniden deneme kararı başarısız.');
    exitCode = 1;
    return;
  }
  print('Yeniden deneme kararı geçti.');
}
