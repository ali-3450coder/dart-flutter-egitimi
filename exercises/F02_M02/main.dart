String label(bool? connected) {
  // Öğrenci kopyasında switch ifadesiyle üç durumu ayır.
  return 'Düzenle';
}

void main() {
  print(label(true));
  print(label(false));
  print(label(null));
}
