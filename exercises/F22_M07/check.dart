import 'dart:io';

import 'message.dart';

void main() {
  if (publicMessage(true, 'saha-a') != 'İşlem tamamlandı.' ||
      publicMessage(true, 'saha-b') != 'İşlem tamamlandı.' ||
      publicMessage(false, 'saha-a') != 'Yanıt kullanılamıyor.' ||
      publicMessage(false, '') != 'Yanıt kullanılamıyor.') {
    print('Dış yanıt kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Dış yanıt kontrolü doğrulandı.');
}
