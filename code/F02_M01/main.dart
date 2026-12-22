String classify(int score) {
  if (score < 0 || score > 100) {
    return 'Geçersiz';
  } else if (score >= 85) {
    return 'İyi';
  } else if (score >= 50) {
    return 'Geçti';
  } else {
    return 'Kaldı';
  }
}

void main() {
  print(classify(-1));
  print(classify(49));
  print(classify(50));
  print(classify(84));
  print(classify(85));
  print(classify(100));
  print(classify(101));
}
