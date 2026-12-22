({int total, bool valid}) priceSummary(int price, int count) {
  if (price < 0 || count < 0) return (total: 0, valid: false);
  return (total: price * count, valid: true);
}

void main() {
  final (:total, :valid) = priceSummary(4, 3);
  print('$total $valid');
}
