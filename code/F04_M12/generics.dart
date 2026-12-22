class Box<T extends Object> {
  final T value;
  Box(this.value);
  R map<R extends Object>(R Function(T) transform) => transform(value);
}

double twice<T extends num>(T value) => value / 1 * 2;

T smaller<T extends Comparable<T>>(T left, T right) =>
    left.compareTo(right) <= 0 ? left : right;

void main() {
  final box = Box<String>('Öykü');
  print(box.map<int>((text) => text.length));
  print(twice<int>(3));
  print(smaller<String>('a', 'b'));
  Object erased = <String>['Dart'];
  print(erased is List<String>);
}
