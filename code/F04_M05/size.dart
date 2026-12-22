enum Size {
  small(1, 'Küçük'),
  large(3, 'Büyük');

  final int units;
  final String label;

  const Size(this.units, this.label);

  int cost(int unitPrice) {
    if (unitPrice < 0) {
      throw ArgumentError('Birim fiyat negatif olamaz');
    }
    return units * unitPrice;
  }
}

void main() {
  for (final size in Size.values) {
    print('${size.name}:${size.label}:${size.cost(4)}');
  }
  print(identical(Size.small, Size.values[0]));
}
