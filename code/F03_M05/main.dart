typedef IntTransform = int Function(int value);

int increment(int value) {
  return value + 1;
}

int applyTwice(IntTransform transform, int value) {
  final first = transform(value);
  return transform(first);
}

void main() {
  IntTransform operation = increment;
  print(operation(4));
  print(applyTwice(operation, 4));
  print(applyTwice((value) => value * 2, 3));
  operation = (value) {
    return value + 3;
  };
  print(operation(4));
}
