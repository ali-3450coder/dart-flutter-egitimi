class Slot<T extends Object> {
  final T value;
  Slot(this.value);
  R convert<R extends Object>(R Function(T) transform) => transform(value);
}

void main() {
  final slot = Slot<String>('Dart');
  print(slot.convert<int>((text) => text.length));
  print(List<int>.from(<Object>[1, 2]));
}
