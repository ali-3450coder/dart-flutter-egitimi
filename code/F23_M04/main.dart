BigInt fee(BigInt units, BigInt price) {
  if (units.isNegative || price.isNegative) {
    throw ArgumentError('Ücret bileşenleri negatif olamaz.');
  }
  return units * price;
}

int confirmations(List<String> chain, String blockId) {
  final index = chain.indexOf(blockId);
  return index < 0 ? 0 : chain.length - index;
}

void main() {
  print('Ücret: ${fee(BigInt.parse('9007199254740993'), BigInt.two)}');
  print('Önce: ${confirmations(['a', 'b', 'c'], 'b')}');
  print('Sonra: ${confirmations(['a', 'd', 'e'], 'b')}');
}
