bool readyNonce(BigInt expected, BigInt candidate) {
  return !expected.isNegative && !candidate.isNegative && expected == candidate;
}
