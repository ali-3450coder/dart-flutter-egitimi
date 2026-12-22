void main() {
  for (var row = 1; row <= 2; row++) {
    for (var column = 1; column <= 3; column++) {
      if (column == 2) {
        break;
      }
      print('$row:$column');
    }
    print('Satır $row bitti');
  }
  print('Tamam');
}
