import 'dart:io';

import 'preview.dart';

void main() {
  if (!mayPreview('a', 'a', 1) ||
      !mayPreview('b', 'b', 2) ||
      mayPreview('a', 'b', 1) ||
      mayPreview('b', 'b', 0) ||
      mayPreview('a', 'a', -1)) {
    print('Önizleme kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Önizleme kontrolü geçti.');
}
