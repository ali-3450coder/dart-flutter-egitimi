import 'dart:io';

import 'status.dart';

void main() {
  if (statusLabel('fresh') != 'Güncel' ||
      statusLabel('stale') != 'Gecikmiş veri' ||
      statusLabel('orphaned') != 'Etkin zincir dışında' ||
      statusLabel('rpc-error') != 'Gösterilemiyor' ||
      statusLabel('unknown') != 'Gösterilemiyor') {
    print('Durum hata ayıklaması başarısız.');
    exitCode = 1;
    return;
  }
  print('Durum hata ayıklaması doğrulandı.');
}
