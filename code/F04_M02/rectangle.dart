class Rectangle {
  final int width;
  final int height;
  final int area;

  Rectangle(int width, int height)
    : width = width,
      height = height,
      area = width * height {
    if (width <= 0 || height <= 0) {
      throw ArgumentError('Boyutlar pozitif olmalı');
    }
  }

  String describe() => '$width x $height = $area';
}

void main() {
  print(Rectangle(3, 4).describe());
}
