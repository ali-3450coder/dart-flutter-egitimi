class Meter {
  int _level = 0;

  Meter(int initial) {
    level = initial;
  }

  int get level => _level;

  set level(int value) {
    if (value < 0 || value > 100) {
      throw ArgumentError('Düzey 0..100 olmalı');
    }
    _level = value;
  }

  int get remaining => 100 - _level;
}
