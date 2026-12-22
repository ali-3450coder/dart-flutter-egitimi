bool mayDisplay(String expectedChain, String reportedChain, int height) {
  return reportedChain == expectedChain && height >= 0;
}
