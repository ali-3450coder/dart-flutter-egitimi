int basePrice() {
  print('Hesap başladı');
  return 40;
}

int totalPrice() {
  final price = basePrice();
  return price + 2;
}

void showReady() {
  print('Hazır');
}

void main() {
  print('Önce');
  final total = totalPrice();
  print(total);
  showReady();
  print('Sonra');
}
