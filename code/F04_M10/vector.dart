final class Vector2 {
  final int x;
  final int y;
  const Vector2(this.x, this.y);

  Vector2 operator +(Vector2 other) => Vector2(x + other.x, y + other.y);

  Vector2 operator -(Vector2 other) => Vector2(x - other.x, y - other.y);

  @override
  bool operator ==(Object other) =>
      other is Vector2 && x == other.x && y == other.y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'Vector2($x, $y)';
}

void main() {
  final first = Vector2(2, 3);
  final equal = Vector2(2, 3);
  print(identical(first, equal));
  print(first == equal);
  print(first.hashCode == equal.hashCode);
  print(first + Vector2(1, -1));
  print(first - Vector2(1, -1));
  print({first, equal}.length);
  final names = <Vector2, String>{first: 'başlangıç'};
  print(names[equal]);
}
