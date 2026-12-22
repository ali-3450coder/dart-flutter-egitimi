int Function(int) makeAccumulator(int initial) {
  var total = initial;
  return (int value) {
    total += value;
    return total;
  };
}

void main() {
  final first = makeAccumulator(10);
  final second = makeAccumulator(0);
  print(first(3));
  print(first(-2));
  print(second(5));
  print(first(0));
}
