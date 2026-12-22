typedef BlockView = ({String chainId, String blockId, int height});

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
  final block = readBlock(
    'demo-a',
    () => (chainId: 'demo-a', blockId: 'yerel-7', height: 7),
  );
  print('${block.chainId}: ${block.blockId}, yükseklik ${block.height}');
}
