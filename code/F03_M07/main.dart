(String, int) describe(String name, int count) => (name, count);

void main() {
  final pair = describe('Çay', 2);
  print(pair.$1);
  print(pair.$2);
  final (label, quantity) = pair;
  print('$label: $quantity');
  final mixed = ('Çay', count: 2, true);
  print(mixed.$2);
  print(mixed.count);
  final single = (7,);
  print(single.$1);
}
