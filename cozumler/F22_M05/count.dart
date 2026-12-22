int relevantCount(List<String> ranked, Set<String> relevant, int limit) {
  if (limit < 0) throw ArgumentError('Sonuç sınırı negatif olamaz.');
  return ranked.take(limit).toSet().intersection(relevant).length;
}
