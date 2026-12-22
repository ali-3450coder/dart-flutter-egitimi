import 'main.dart';

double? recallAtK(
  ({int setup, int account}) query,
  Map<String, ({int setup, int account})> documents,
  Set<String> relevant,
  int limit,
) {
  if (relevant.isEmpty) return null;
  final ranked = retrieve(query, documents, limit);
  final hits = ranked.where(relevant.contains).length;
  return hits / relevant.length;
}

void main() {
  final documents = {
    'hesap': (setup: 0, account: 3),
    'kurulum': (setup: 3, account: 0),
    'kılavuz': (setup: 1, account: 1),
  };
  final recall = recallAtK(
    (setup: 2, account: 1),
    documents,
    {'kurulum', 'kılavuz'},
    2,
  );
  print('Recall@2: $recall');
}
