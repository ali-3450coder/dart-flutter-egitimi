typedef IntTransform = int Function(int value);

int applyOnce(IntTransform transform, int value) {
  return transform(value);
}

void main() {
  print(applyOnce((value) => value + 1, 4));
}
