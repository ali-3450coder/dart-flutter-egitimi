bool fitsContext(int window, int input, int reserve) {
  if (window <= 0 || input < 0 || reserve < 0 || reserve > window) {
    return false;
  }
  return input <= window - reserve;
}
