int estimateCost(int inputTokens, int outputTokens) {
  if (inputTokens < 0 || outputTokens < 0) {
    throw ArgumentError('Token sayısı negatif olamaz.');
  }
  // Girdi ve çıktı için farklı sentetik birim fiyatlar kullan.
  return inputTokens * 2 + outputTokens * 5;
}
