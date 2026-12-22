import 'main.dart';

bool rejects(Map<String, Object?> row, String source) {
  try {
    readBlock(row, 'a', source);
    return false;
  } on FormatException {
    return true;
  }
}

void main() {
  const row = {
    'chain': 'a',
    'id': 'b',
    'height': 0,
    'observedAt': 0,
    'source': 'yabancı',
  };
  final block = readBlock(row, 'a', 'fixture');
  if (block !=
          (
            id: 'b',
            height: 0,
            origin: (chain: 'a', source: 'fixture', observedAt: 0),
          ) ||
      !rejects({...row, 'chain': 'c'}, 'fixture') ||
      !rejects({...row, 'observedAt': -1}, 'fixture') ||
      !rejects({...row, 'height': '0'}, 'fixture') ||
      !rejects({...row, 'id': ' '}, 'fixture') ||
      !rejects(row, ' ')) {
    throw StateError('Köken sözleşmesi uyuşmadı.');
  }
  print('Ağ ve köken sözleşmesi doğrulandı.');
}
