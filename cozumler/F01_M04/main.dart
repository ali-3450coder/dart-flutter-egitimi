void main() {
  int age = 18;
  bool paid = true;
  bool blocked = false;
  bool eligible = (age >= 18) && paid && !blocked;
  print('Uygun: $eligible');
  print('Ödeme veya engel: ${blocked || paid}');
}
