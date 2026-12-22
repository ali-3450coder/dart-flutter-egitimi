typedef Origin = ({String chain, String source, int observedAt});
typedef Block = ({String id, int height, Origin origin});

Block readBlock(Map<String, Object?> row, String expectedChain, String source) {
  final chain = row['chain'];
  final id = row['id'];
  final height = row['height'];
  final time = row['observedAt'];
  if (chain != expectedChain ||
      id is! String ||
      id.trim().isEmpty ||
      height is! int ||
      height < 0 ||
      time is! int ||
      time < 0 ||
      source.trim().isEmpty) {
    throw const FormatException('Blok kaynağı veya alanı uyuşmadı.');
  }
  return (
    id: id,
    height: height,
    origin: (chain: expectedChain, source: source, observedAt: time),
  );
}

void main() {
  final block = readBlock(
    {'chain': 'test-a', 'id': 'blok-7', 'height': 7, 'observedAt': 10},
    'test-a',
    'yerel-kaynak',
  );
  print(
    '${block.id}: ${block.origin.chain} / ${block.origin.source} / ${block.origin.observedAt}',
  );
}
