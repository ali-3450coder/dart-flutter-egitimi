import 'dart:io';

import 'decision.dart';

void main() {
  if (!mayShow('summary', true) ||
      !mayShow('outline', true) ||
      mayShow('summary', false) ||
      mayShow('outline', false) ||
      mayShow('other', true) ||
      mayShow(null, true) ||
      mayShow(4, true)) {
    print('Önizleme politikası başarısız.');
    exitCode = 1;
    return;
  }
  print('Önizleme politikası doğrulandı.');
}
