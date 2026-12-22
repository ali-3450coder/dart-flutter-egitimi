class Slot<T extends Object> {
  final T value;
  Slot(this.value);
}

void main() {
  print(Slot<String>('Dart').value);
}
