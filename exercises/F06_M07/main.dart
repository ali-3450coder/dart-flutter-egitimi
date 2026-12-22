import 'dart:isolate';

int calculate() {
  var total = 0;
  for (var value = 1; value <= 4; value++) {
    total += value;
  }
  return total;
}

Future<void> main() async {
  print(await Isolate.run<int>(calculate));
}
