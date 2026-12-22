import 'main.dart';

void main() {
  const query = (setup: 1, account: 0);
  const tied = {'b': (setup: 2, account: 9), 'a': (setup: 2, account: 0)};
  if (retrieve(query, tied, 5).join(',') != 'a,b' ||
      retrieve(query, tied, 1).single != 'a' ||
      retrieve(query, tied, 0).isNotEmpty ||
      retrieve(query, {}, 2).isNotEmpty) {
    throw StateError('Sıralama veya sınır yanlış.');
  }
  print('Puan eşitliği ve sonuç sınırları doğrulandı.');
}
