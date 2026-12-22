int tracedSum(int n) {
  print('Giriş: $n');
  if (n == 0) {
    print('Temel: 0');
    return 0;
  }
  final smaller = tracedSum(n - 1);
  final result = n + smaller;
  print('Dönüş: $n + $smaller = $result');
  return result;
}

void main() {
  print(tracedSum(3));
}
