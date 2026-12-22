String selectMode([String? mode = 'auto']) {
  return mode ?? 'Kapalı';
}

int totalPrice(int unitPrice, [int quantity = 1, int discount = 0]) {
  return unitPrice * quantity - discount;
}

void main() {
  print(selectMode());
  print(selectMode(null));
  print(selectMode(''));
  print(totalPrice(20));
  print(totalPrice(20, 2));
  print(totalPrice(20, 1, 5));
}
