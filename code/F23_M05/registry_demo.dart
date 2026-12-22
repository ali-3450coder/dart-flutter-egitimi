typedef BlockView = ({String chainId, String blockId, int height});

const trustedChains = {'anahtar-a': 'demo-a', 'anahtar-b': 'demo-b'};

BlockView readBlock(String expectedChain, BlockView Function() source) {
  final block = source();
  if (block.chainId != expectedChain) {
    throw const FormatException('Ağ kimliği uyuşmadı.');
  }
  if (block.blockId.trim().isEmpty || block.height < 0) {
    throw const FormatException('Blok görünümü geçersiz.');
  }
  return block;
}

void main() {
  final expected = trustedChains['anahtar-b']!;
  final block = readBlock(
    expected,
    () => (chainId: 'demo-b', blockId: 'yerel-0', height: 0),
  );
  print('${block.chainId}: ${block.blockId}, yükseklik ${block.height}');

  final sameBlock = (chainId: 'demo-b', blockId: 'yerel-0', height: 0);
  print('Kayıt karşılaştırması (== ile): ${block == sameBlock}');
}
