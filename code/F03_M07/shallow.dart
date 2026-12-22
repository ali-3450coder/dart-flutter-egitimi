void main() {
  var value = (items: <int>[1], count: 1);
  value.items.add(2);
  print(value.items);
  value = (items: <int>[9], count: 2);
  print(value.items);
}
