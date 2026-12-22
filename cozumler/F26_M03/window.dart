bool withinWindow(int minute, int center, int window) {
  return window >= 0 && (minute - center).abs() <= window;
}
