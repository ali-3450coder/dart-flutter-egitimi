void main() {
  outer:
  for (var row = 1; row <= 3; row++) {
    for (var column = 1; column <= 3; column++) {
      if (row == 2 && column == 2) {
        print('Bulundu $row:$column');
        break outer;
      }
      print('$row:$column');
    }
  }
  print('Bitti');
}
