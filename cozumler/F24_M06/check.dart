import 'dart:io';

import 'capacity.dart';

void main() {
  if (!mayOffer(0, 1) ||
      !mayOffer(2, 3) ||
      mayOffer(3, 3) ||
      mayOffer(4, 3) ||
      mayOffer(-1, 3) ||
      mayOffer(0, 0)) {
    print('Kapasite kararı başarısız.');
    exitCode = 1;
    return;
  }
  print('Kapasite kararı geçti.');
}
