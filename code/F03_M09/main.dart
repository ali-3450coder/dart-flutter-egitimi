int? discounted(int price, {int percent = 0}) {
  if (price < 0 || percent < 0 || percent > 100) return null;
  return price * (100 - percent) ~/ 100;
}

void main() {
  print(discounted(50, percent: 20));
  print(discounted(50, percent: 20));
  print(discounted(50));
  print(discounted(-1));
}
