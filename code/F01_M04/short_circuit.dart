bool initialValue() {
  return false;
}

bool right() {
  print('Sağ değerlendirildi');
  return true;
}

void main() {
  bool left = initialValue();
  print(left && right());
  left = !left;
  print(left || right());
  print(left && right());
  left = !left;
  print(left || right());
  int divisor = 0;
  print((divisor != 0) && (10 ~/ divisor > 1));
}
