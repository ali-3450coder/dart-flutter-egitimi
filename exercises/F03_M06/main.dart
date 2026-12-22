int Function() makeCounter(int start) {
  var current = start;
  return () {
    current++;
    return current;
  };
}

void main() {
  final counter = makeCounter(0);
  print(counter());
}
