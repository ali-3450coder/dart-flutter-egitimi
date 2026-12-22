int Function() makeCounter(int start) {
  var current = start;
  return () {
    current++;
    return current;
  };
}

void main() {
  final first = makeCounter(0);
  final second = makeCounter(10);
  print(first());
  print(first());
  print(second());
  print(first());
}
