void main() {
  final Object? input = <int>[1];
  if (input case [int first]) {
    print(first);
  } else {
    print('ret');
  }
}
