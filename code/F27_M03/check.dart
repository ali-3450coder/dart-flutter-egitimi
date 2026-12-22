import 'main.dart';

void main() {
  const cached = (chain: 'a', block: 'b', observedAt: 10);
  if (classify(cached, 'b', {'b'}, 10) != 'wrong-chain' ||
      classify(cached, 'a', {}, 10) != 'orphaned' ||
      classify(cached, 'a', {'b'}, 9) != 'invalid-time' ||
      classify((chain: 'a', block: 'b', observedAt: -1), 'a', {'b'}, 0) !=
          'invalid-time' ||
      classify(cached, 'a', {'b'}, 20) != 'fresh' ||
      classify(cached, 'a', {'b'}, 21) != 'stale') {
    throw StateError('Zincir veya veri yaşı sözleşmesi uyuşmadı.');
  }
  print('Reorg, ağ ve yaş kararları doğrulandı.');
}
