void show(int temperature) {
  if (temperature < 10) {
    print('Soğuk');
  } else if (temperature < 25) {
    print('Ilık');
  } else {
    print('Sıcak');
  }
}

void main() {
  show(9);
  show(10);
  show(24);
  show(25);
}
