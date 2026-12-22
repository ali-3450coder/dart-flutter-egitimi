import 'dart:io';

import 'nonce.dart';

void main() {
  final expected = BigInt.parse('9007199254740993');
  if (!readyNonce(expected, expected) ||
      readyNonce(expected, expected + BigInt.one) ||
      readyNonce(expected, expected - BigInt.one) ||
      readyNonce(-BigInt.one, -BigInt.one) ||
      !readyNonce(BigInt.zero, BigInt.zero)) {
    print('Nonce kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Nonce kontrolü geçti.');
}
