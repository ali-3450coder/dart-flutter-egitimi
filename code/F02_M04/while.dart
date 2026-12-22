void show() {
  var i = 0;
  while (i < 3) {
    i++;
    if (i == 2) {
      continue;
    }
    print(i);
  }
  print('Bitti');
}

void main() {
  show();
}
