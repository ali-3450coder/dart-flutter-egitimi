int total(List<int> values) {
  var result = 0;
  for (final value in values) {
    result += value;
  }
  return result;
}

void main() {
  print('toplam: ${total([1, 2, 3])}');
  // Öğrenci kopyasında boş liste ve negatif değer denetimlerini ekle.
}
