int sumEven(int limit) {
  var total = 0;
  for (var i = 2; i <= limit; i += 2) {
    total += i;
  }
  return total;
}

void main() {
  print(sumEven(0));
  print(sumEven(1));
  print(sumEven(2));
  print(sumEven(6));
}
