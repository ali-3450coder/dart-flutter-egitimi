import 'main.dart';

void main() {
  if (fee(BigInt.zero, BigInt.two) != BigInt.zero ||
      confirmations([], 'a') != 0 ||
      confirmations(['a'], 'a') != 1 ||
      confirmations(['a', 'b', 'c'], 'b') != 2 ||
      confirmations(['a', 'd', 'e'], 'b') != 0) {
    throw StateError('Sınır davranışı uyuşmadı.');
  }
  try {
    fee(-BigInt.one, BigInt.two);
  } on ArgumentError {
    print('Zincir ve ücret sınırları doğrulandı.');
    return;
  }
  throw StateError('Negatif ücret girdisi kabul edildi.');
}
