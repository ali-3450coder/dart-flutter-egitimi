void main() {
  const first = [1, 2];
  const second = [1, 2];
  final mutable = [1, 2];
  mutable[0] = 9;
  print(identical(first, second));
  print(first);
  print(mutable);
}
