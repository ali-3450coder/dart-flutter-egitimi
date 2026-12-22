int multiplyByAddition(int value, int count) {
  if (count < 0) {
    return -1;
  }
  if (count == 0) {
    return 0;
  }
  return value + multiplyByAddition(value, count - 1);
}

int multiplyLoop(int value, int count) {
  if (count < 0) {
    return -1;
  }
  var total = 0;
  for (var i = 0; i < count; i++) {
    total += value;
  }
  return total;
}

void main() {
  print(multiplyByAddition(7, 0));
  print(multiplyByAddition(7, 1));
  print(multiplyByAddition(7, 4));
  print(multiplyByAddition(0, 3));
  print(multiplyByAddition(7, -1));
}
