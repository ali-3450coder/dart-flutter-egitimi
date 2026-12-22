bool mayRetry(int attempts, int maxAttempts, bool isTemporary) {
  return isTemporary && attempts >= 1 && attempts < maxAttempts;
}
