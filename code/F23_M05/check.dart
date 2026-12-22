import 'main.dart';

bool rejects(BlockView block) {
  try {
    readBlock('demo-a', () => block);
    return false;
  } on FormatException {
    return true;
  }
}

void main() {
  if (!rejects((chainId: 'demo-b', blockId: 'yerel-7', height: 7)) ||
      !rejects((chainId: 'demo-a', blockId: ' ', height: 7)) ||
      !rejects((chainId: 'demo-a', blockId: 'yerel-7', height: -1)) ||
      readBlock(
            'demo-b',
            () => (chainId: 'demo-b', blockId: 'yerel-0', height: 0),
          ).height !=
          0) {
    throw StateError('Gezgin sözleşmesi uyuşmadı.');
  }
  print('Ağ ve blok doğrulaması geçti.');
}
