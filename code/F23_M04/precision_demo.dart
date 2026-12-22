BigInt feePrecise(BigInt units, BigInt price) => units * price;

double feeImprecise(double units, double price) => units * price;

void main() {
  final units = BigInt.parse('9007199254740993');
  final precise = feePrecise(units, BigInt.two);

  final impreciseUnits = double.parse('9007199254740993');
  final imprecise = feeImprecise(impreciseUnits, 2);

  print('BigInt birim: $units');
  print('double birim: ${impreciseUnits.toStringAsFixed(0)}');
  print('BigInt ücret: $precise');
  print('double ücret: ${imprecise.toStringAsFixed(0)}');
  print('Fark var mı: ${precise.toString() != imprecise.toStringAsFixed(0)}');
}
