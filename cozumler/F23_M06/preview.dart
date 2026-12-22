bool mayPreview(String expectedChain, String reportedChain, int amount) {
  return expectedChain == reportedChain && amount > 0;
}
