import 'main.dart';

List<Block> filterBlocks(
  List<Map<String, Object?>> rows,
  String expectedChain,
  String source,
) {
  final kept = <Block>[];
  for (final row in rows) {
    try {
      kept.add(readBlock(row, expectedChain, source));
    } on FormatException {
      continue;
    }
  }
  return kept;
}

void main() {
  final rows = [
    {'chain': 'test-a', 'id': 'blok-0', 'height': 0, 'observedAt': 0},
    {'chain': 'test-a', 'id': 'blok-8', 'height': 8, 'observedAt': 11},
    {'chain': 'test-b', 'id': 'blok-8', 'height': 8, 'observedAt': 11},
    {'chain': 'test-a', 'id': '  ', 'height': 9, 'observedAt': 12},
  ];
  final kept = filterBlocks(rows, 'test-a', 'yerel-kaynak');
  print('${rows.length} satırdan ${kept.length} blok kabul edildi.');
  for (final block in kept) {
    print('${block.id}: yükseklik ${block.height}, gözlem ${block.origin.observedAt}');
  }
}
