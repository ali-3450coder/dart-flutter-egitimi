class LineItem {
  final int unitPrice;
  final int quantity;
  final int total;

  LineItem(this.unitPrice, this.quantity) : total = unitPrice * quantity {
    if (unitPrice < 0 || quantity < 1) {
      throw ArgumentError('Fiyat negatif olamaz, adet pozitif olmalı');
    }
  }

  LineItem.free(this.quantity) : unitPrice = 0, total = 0 {
    if (quantity < 1) {
      throw ArgumentError('Adet pozitif olmalı');
    }
  }

  String describe() => '$unitPrice / $quantity / $total';
}

void main() {
  print(LineItem(5, 3).describe());
  print(LineItem.free(2).describe());
}
