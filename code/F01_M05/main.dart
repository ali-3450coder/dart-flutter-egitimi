void main() {
  int explicitCount = 3;
  var inferredCount = 3;
  print(explicitCount + inferredCount);
  inferredCount = 8;
  print(inferredCount);
}
