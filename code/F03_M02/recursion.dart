int sumDown(int n) {
  if (n < 0) {
    return -1;
  }
  if (n == 0) {
    return 0;
  }
  return n + sumDown(n - 1);
}

int sumLoop(int n) {
  if (n < 0) {
    return -1;
  }
  var total = 0;
  for (var current = 1; current <= n; current++) {
    total += current;
  }
  return total;
}

void main() {
  for (final n in <int>[0, 1, 4, -2]) {
    print('$n: ${sumDown(n)} / ${sumLoop(n)}');
  }
}
