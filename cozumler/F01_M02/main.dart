void main() {
  int items = 23;
  int boxSize = 4;
  int fullBoxes = items ~/ boxSize;
  int remainingItems = items % boxSize;
  print(fullBoxes);
  print(remainingItems);
  print(items / boxSize);
}
