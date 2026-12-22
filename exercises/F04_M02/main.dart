class LineItem {
  final int unitPrice;
  final int quantity;
  final int total;

  LineItem(this.unitPrice, this.quantity) : total = 0;

  LineItem.free(this.quantity) : unitPrice = 0, total = 0;

  String describe() => '$unitPrice / $quantity / $total';
}

void main() {
  print(LineItem(5, 3).describe());
  print(LineItem.free(2).describe());
}
