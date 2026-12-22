bool validOrigin(String expected, String reported, int observedAt) {
  return expected == reported && observedAt >= 0;
}
