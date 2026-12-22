import 'dart:io';

import 'handoff.dart';

void main() {
  if (!readyForHandoff(true, true, true) ||
      readyForHandoff(false, true, true) ||
      readyForHandoff(true, false, true) ||
      readyForHandoff(true, true, false)) {
    print('Teslim kararı başarısız.');
    exitCode = 1;
    return;
  }
  print('Teslim kararı doğrulandı.');
}
