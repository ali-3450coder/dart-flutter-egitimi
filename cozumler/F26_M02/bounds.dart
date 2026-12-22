bool withinBounds(int bytes, int records) {
  return bytes >= 1 && bytes <= 1024 && records >= 1 && records <= 5;
}
