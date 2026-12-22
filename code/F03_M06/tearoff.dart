int increment(int value) => value + 1;

void main() {
  int Function(int) operation = increment;
  print(operation(4));

  var word = 'dart';
  final bound = word.toUpperCase;
  final deferred = () => word.toUpperCase();
  word = 'flutter';
  print(bound());
  print(deferred());
}
