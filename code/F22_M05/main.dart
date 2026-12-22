List<String> retrieve(
  ({int setup, int account}) query,
  Map<String, ({int setup, int account})> documents,
  int limit,
) {
  if (limit < 0) throw ArgumentError('Sonuç sınırı negatif olamaz.');
  final scored = [
    for (final doc in documents.entries)
      (
        id: doc.key,
        score:
            query.setup * doc.value.setup + query.account * doc.value.account,
      ),
  ];
  scored.sort((a, b) {
    final scoreOrder = b.score.compareTo(a.score);
    return scoreOrder == 0 ? a.id.compareTo(b.id) : scoreOrder;
  });
  return scored.take(limit).map((doc) => doc.id).toList();
}

void main() {
  final results = retrieve(
    (setup: 2, account: 1),
    {
      'hesap': (setup: 0, account: 3),
      'kurulum': (setup: 3, account: 0),
      'kılavuz': (setup: 1, account: 1),
    },
    2,
  );
  print(results.join(', '));
}
