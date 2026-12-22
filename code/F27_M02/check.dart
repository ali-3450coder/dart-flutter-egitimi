import 'dart:io';

import 'portfolio.dart';

void main() {
  final raw = File('fixture.json').readAsStringSync();
  final p = readPortfolio(raw, 'demo-a', 7);
  if (p.balance != BigInt.parse('9007199254740993') ||
      p.txId != 'yerel-1' ||
      p.amount != BigInt.from(12)) {
    throw StateError('Tam sayı veya işlem sözleşmesi uyuşmadı.');
  }
  final alternate = raw.replaceFirst('"id":7', '"id":8');
  if (readPortfolio(alternate, 'demo-a', 8) != p) {
    throw StateError('Alternatif istek kimliği kabul edilmedi.');
  }
  try {
    readPortfolio(raw, 'demo-a', 8);
    throw StateError('Uyuşmayan istek kimliği kabul edildi.');
  } on FormatException {
    // Sabit dosya yalnız kendi istek kimliğiyle eşleşir.
  }
  for (final malformed in [
    raw.replaceFirst('"id":7', '"id":7.0'),
    raw.replaceFirst('demo-a', 'demo-b'),
    raw.replaceFirst('"12"', '12'),
    raw.replaceFirst('"12"', '"-1"'),
    '{"jsonrpc":"2.0","id":7,"error":{"code":-1}}',
    '{"jsonrpc":"2.0","id":7,"result":{},"error":null}',
  ]) {
    try {
      readPortfolio(malformed, 'demo-a', 7);
    } on FormatException {
      continue;
    }
    throw StateError('Geçersiz sonuç kabul edildi.');
  }
  try {
    readPortfolio(
      '{"jsonrpc":"2.0","id":7,"error":{"code":-1,"message":"özel"}}',
      'demo-a',
      7,
    );
  } on StateError catch (error) {
    if (error.message != 'Düğüm okuma hatası: -1') rethrow;
    print('RPC şeması, hata ve büyük miktar doğrulandı.');
    return;
  }
  throw StateError('RPC hatası kabul edildi.');
}
