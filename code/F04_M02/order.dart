int trace(String label, int value) {
  print(label);
  return value;
}

class Sample {
  int first = trace('alan', 1);
  final int second;

  Sample(int input) : second = trace('initializer', input) {
    print('gövde: $first / $second');
  }
}

void main() {
  Sample(trace('argüman', 2));
  Sample(trace('argüman', 3));
}
