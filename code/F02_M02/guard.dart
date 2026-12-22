String classify(int score, bool published) {
  return switch (score) {
    < 0 || > 100 => 'Geçersiz',
    >= 50 when published => 'Geçti',
    >= 50 => 'Bekliyor',
    _ => 'Kaldı',
  };
}

void main() {
  print(classify(-1, true));
  print(classify(50, true));
  print(classify(50, false));
  print(classify(49, true));
  print(classify(101, false));
}
