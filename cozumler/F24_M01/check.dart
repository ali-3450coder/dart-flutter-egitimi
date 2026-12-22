import 'dart:io';

import 'config.dart';

bool rejects(String value) {
  try {
    readPort({'APP_PORT': value});
    return false;
  } on FormatException {
    return true;
  }
}

void main() {
  if (readPort({}) != 0 ||
      readPort({'APP_PORT': '8080'}) != 8080 ||
      readPort({'APP_PORT': '65535'}) != 65535 ||
      !rejects('x') ||
      !rejects('-1') ||
      !rejects('65536') ||
      !rejects('0x10')) {
    print('Port yapılandırması başarısız.');
    exitCode = 1;
    return;
  }
  print('Port yapılandırması geçti.');
}
