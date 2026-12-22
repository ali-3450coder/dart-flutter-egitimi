import 'dart:io';

import 'policy.dart';

void main() {
  if (!mayReadDetail(true, true) ||
      mayReadDetail(true, false) ||
      mayReadDetail(false, true) ||
      mayReadDetail(false, false)) {
    print('Ayrıntı kararı başarısız.');
    exitCode = 1;
    return;
  }
  print('Ayrıntı kararı geçti.');
}
