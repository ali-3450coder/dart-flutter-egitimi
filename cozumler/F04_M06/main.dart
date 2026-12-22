abstract interface class Measurer {
  int measure(String input);
}

class TrimLength implements Measurer {
  @override
  int measure(String input) => input.trim().length;
}

void main() {
  final Measurer measurer = TrimLength();
  print(measurer.measure('  Dart  '));
}
