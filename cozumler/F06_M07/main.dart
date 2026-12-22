import 'dart:isolate';

int calculate() {
  var total = 0;
  for (var value = 1; value <= 6; value++) {
    total += value * value;
  }
  return total;
}

Future<void> main() async {
  print('kare toplamı: ${await Isolate.run<int>(calculate)}');
}
