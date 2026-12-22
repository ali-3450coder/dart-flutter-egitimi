class Counter {
  final String label;
  int value = 0;

  Counter(this.label);

  bool add(int amount) {
    if (amount <= 0) return false;
    value += amount;
    return true;
  }

  String describe() => '$label: $value';
}

void main() {
  final tea = Counter('Çay');
  final water = Counter('Su');
  print(tea.add(2));
  print(tea.describe());
  print(water.describe());
  print(tea.add(-1));
  print(tea.value);
}
