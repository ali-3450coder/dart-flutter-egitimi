import 'dart:io';

import 'reader.dart';

void main() {
  final raw = File('fixture.json').readAsStringSync();
  final fresh = readSnapshot(raw, 'demo-a', {'b'}, 20);
  final stale = readSnapshot(raw, 'demo-a', {'b'}, 21);
  final hidden = [
    readSnapshot(raw, 'a', {'b'}, 20),
    readSnapshot(raw, 'demo-a', {'c'}, 20),
    readSnapshot(
      '{"jsonrpc":"2.0","id":1,"error":{"code":-1,"message":"iç"}}',
      'demo-a',
      {'b'},
      20,
    ),
  ];
  if (fresh.state != 'fresh' ||
      fresh.balance != BigInt.parse('9007199254740993') ||
      fresh.block != 'b' ||
      fresh.tx != 'yerel-1' ||
      stale.state != 'stale' ||
      stale.block != 'b' ||
      hidden.map((value) => value.state).join(',') !=
          'wrong-chain,orphaned,rpc-error' ||
      hidden.any(
        (value) =>
            value.block != null || value.balance != null || value.tx != null,
      )) {
    throw StateError('Salt okunur görünüm sözleşmesi uyuşmadı.');
  }
  try {
    readSnapshot(raw.replaceFirst('9007199254740993', 'x'), 'demo-a', {
      'b',
    }, 20);
  } on FormatException {
    print('ChainLens yerel görünüm ve ret matrisi doğrulandı.');
    return;
  }
  throw StateError('Bozuk miktar kabul edildi.');
}
