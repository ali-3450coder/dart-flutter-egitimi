import 'dart:io';

import 'release.dart';

void main() {
  if (!ready(true, true, true) ||
      ready(false, true, true) ||
      ready(true, false, true) ||
      ready(true, true, false)) {
    print('Yayın kararı başarısız.');
    exitCode = 1;
    return;
  }
  print('Yayın kararı doğrulandı.');
}
