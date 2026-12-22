void main() {
  const int unitPrice = 12;
  const quantity = 3;
  const total = unitPrice * quantity;
  final String title = 'Sipariş';
  var discount = 2;
  final payable = total - discount;
  discount = 5;
  print('$title: $total');
  print('Ödenecek: $payable, yeni indirim: $discount');
}
