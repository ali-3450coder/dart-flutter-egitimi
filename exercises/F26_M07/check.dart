import 'dart:io';

import 'audit.dart';

void main() {
  if (summaryLine(403, 'özel') != 'event_read status=403' ||
      summaryLine(200, 'başka') != 'event_read status=200') {
    print('Rapor kaydı başarısız.');
    exitCode = 1;
    return;
  }
  print('Rapor kaydı doğrulandı.');
}
