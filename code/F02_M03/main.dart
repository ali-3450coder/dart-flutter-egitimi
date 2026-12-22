int sumTo(int limit) {
  var total = 0;
  for (var i = 1; i <= limit; i++) {
    total += i;
  }
  return total;
}

void main() {
  print(sumTo(0));
  print(sumTo(1));
  print(sumTo(4));
}
