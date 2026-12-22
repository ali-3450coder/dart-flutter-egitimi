import 'dart:io';

import 'result.dart';

bool rejects(Map<String, Object?> response, {int expectedId = 5}) {
  try {
    resultText(response, expectedId);
    return false;
  } on FormatException {
    return true;
  }
}

void main() {
  const otherResponse = {'jsonrpc': '2.0', 'id': 8, 'result': 'ikinci'};
  if (resultText({'jsonrpc': '2.0', 'id': 5, 'result': 'ok'}, 5) != 'ok' ||
      resultText(otherResponse, 8) != 'ikinci' ||
      !rejects(otherResponse, expectedId: 9) ||
      !rejects({'jsonrpc': '2.0', 'id': 4, 'result': 'ok'}) ||
      !rejects({'jsonrpc': '2.0', 'id': '5', 'result': 'ok'}) ||
      !rejects({'jsonrpc': '2.0', 'id': 5.0, 'result': 'ok'}) ||
      !rejects({'jsonrpc': '2.0', 'result': 'ok'}) ||
      !rejects({'jsonrpc': '2.0', 'id': 5, 'result': 3}) ||
      !rejects({'jsonrpc': '2.0', 'id': 5, 'result': 'ok', 'error': null}) ||
      !rejects({'jsonrpc': '1.0', 'id': 5, 'result': 'ok'})) {
    print('Sonuç zarfı kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Sonuç zarfı kontrolü geçti.');
}
