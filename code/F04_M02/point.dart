class Point {
  final int x;
  final int y;

  Point(this.x, this.y);

  Point.origin() : x = 0, y = 0;

  Point.named({required this.x, this.y = 0});

  String describe() => '($x, $y)';
}

void main() {
  print(Point(2, 3).describe());
  print(Point.origin().describe());
  print(Point.named(x: 4).describe());
  print(Point.named(y: 8, x: 5).describe());
}
