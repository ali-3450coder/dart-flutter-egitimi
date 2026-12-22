int totalPrice(int unitPrice, [int quantity = 1, int discount = 0]) {
  if (unitPrice < 0 || quantity <= 0 || discount < 0) {
    return -1;
  }
  final total = unitPrice * quantity - discount;
  if (total < 0) {
    return 0;
  }
  return total;
}

void main() {
  print(totalPrice(20));
  print(totalPrice(20, 2));
  print(totalPrice(20, 1, 5));
  print(totalPrice(20, 1, 25));
  print(totalPrice(20, 0));
  print(totalPrice(-1));
  print(totalPrice(20, 1, -1));
  print(totalPrice(0, 1));
}
