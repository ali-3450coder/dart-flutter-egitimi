void main() {
  var count = 3;
  late final snapshot = count;
  count = 8;
  print(snapshot);
  count = 9;
  print(snapshot);
  print(count);
}
