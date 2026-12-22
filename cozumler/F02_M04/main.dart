int sumSelected(int limit) {
  var total = 0;
  for (var i = 1; i <= limit; i++) {
    if (i == 7) {
      break;
    }
    if (i % 3 == 0) {
      continue;
    }
    total += i;
  }
  return total;
}

void main() {
  print(sumSelected(0));
  print(sumSelected(3));
  print(sumSelected(6));
  print(sumSelected(9));
}
