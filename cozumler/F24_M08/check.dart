import 'dart:io';

import 'log.dart';

void main() {
  if (publicLog(200, 'demo-1', 'sentetik') != 'status=200 id=demo-1' ||
      publicLog(400, null, 'sentetik') != 'status=400 id=invalid') {
    print('Kayıt sözleşmesi başarısız.');
    exitCode = 1;
    return;
  }
  print('Kayıt sözleşmesi geçti.');
}
