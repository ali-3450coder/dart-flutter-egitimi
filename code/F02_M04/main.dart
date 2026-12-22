int sumSelected(int limit) {
  var total = 0;
  for (var i = 1; i <= limit; i++) {
    if (i == 5) {
      break;
    }
    if (i % 2 == 0) {
      continue;
    }
    total += i;
  }
  return total;
}

void main() {
  print(sumSelected(0));
  print(sumSelected(4));
  print(sumSelected(8));
}
