String describe(String name, [String? city, int copies = 1]) {
  return '$name | ${city ?? "Şehir yok"} | $copies';
}

void main() {
  print(describe('İpek'));
  print(describe('İpek', 'İzmir'));
  print(describe('İpek', 'İzmir', 2));
  print(describe('İpek', null, 3));
  print(describe('İpek', '', 1));
}
