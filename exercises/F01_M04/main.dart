void main() {
  int age = 17;
  bool paid = true;
  bool blocked = false;
  bool eligible = (age >= 18) && paid && !blocked;
  print(eligible);
}
