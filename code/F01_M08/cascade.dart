List<int>? items;

void main() {
  final skipped = items
    ?..[0] = 9
    ..[1] = 8;
  print(skipped);
  items = [1, 2];
  final changed = items
    ?..[0] = 9
    ..[1] = 8;
  print(changed);
}
