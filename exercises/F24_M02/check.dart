import 'dart:io';

import 'page.dart';

void main() {
  if (!acceptsPage('1') ||
      !acceptsPage('3') ||
      !acceptsPage('5') ||
      acceptsPage(null) ||
      acceptsPage('0') ||
      acceptsPage('6') ||
      acceptsPage('2.0') ||
      acceptsPage('0x3')) {
    print('Sayfa doğrulaması başarısız.');
    exitCode = 1;
    return;
  }
  print('Sayfa doğrulaması geçti.');
}
