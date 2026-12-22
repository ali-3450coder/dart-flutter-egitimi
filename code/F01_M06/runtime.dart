void main() {
  var count = 3;
  final int snapshot;
  snapshot = count;
  count = 8;
  print(snapshot);
  print(count);
}
