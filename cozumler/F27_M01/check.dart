import 'dart:io';

import 'origin.dart';

void main() {
  if (!validOrigin('a', 'a', 0) ||
      !validOrigin('b', 'b', 12) ||
      validOrigin('a', 'b', 12) ||
      validOrigin('b', 'b', -1)) {
    print('Köken kararı başarısız.');
    exitCode = 1;
    return;
  }
  print('Köken kararı geçti.');
}
