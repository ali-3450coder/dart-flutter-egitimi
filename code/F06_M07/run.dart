import 'dart:isolate';

int counter = 0;

int sumSquares() {
  counter = 99;
  var total = 0;
  for (var value = 1; value <= 5; value++) {
    total += value * value;
  }
  return total;
}

Future<void> main() async {
  final total = await Isolate.run<int>(sumSquares, debugName: 'kare-toplamı');
  print('sonuç: $total');
  print('ana counter: $counter');
}
