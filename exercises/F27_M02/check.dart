import 'dart:io';

import 'units.dart';

bool rejects(String input) {
  try {
    readUnits(input);
    return false;
  } on FormatException {
    return true;
  }
}

void main() {
  if (readUnits('9007199254740993') != BigInt.parse('9007199254740993') ||
      readUnits('8' * 40) != BigInt.parse('8' * 40) ||
      readUnits('0') != BigInt.zero ||
      !rejects('-1') ||
      !rejects('0x10') ||
      !rejects('') ||
      !rejects('9' * 41)) {
    print('Miktar kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Miktar kontrolü geçti.');
}
