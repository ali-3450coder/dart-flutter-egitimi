String describe(String name, [String? city, int copies = 1]) {
  return '$name | ${city ?? "Şehir yok"} | $copies';
}

void main() {
  print(describe('İpek'));
}
