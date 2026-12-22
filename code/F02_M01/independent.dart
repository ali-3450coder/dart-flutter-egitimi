void show(int score) {
  if (score >= 50) {
    print('Geçti');
  }
  if (score >= 85) {
    print('İyi');
  }
}

void main() {
  show(85);
}
