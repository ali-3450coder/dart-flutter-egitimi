import 'dart:io';

import 'label.dart';

void main() {
  if (statusLabel('live') != 'Güncel' ||
      statusLabel('cached') != 'Önbellekten' ||
      statusLabel('unavailable') != 'Erişilemiyor' ||
      statusLabel('unknown') != 'Bilinmiyor') {
    print('Durum etiketi başarısız.');
    exitCode = 1;
    return;
  }
  print('Durum etiketi geçti.');
}
