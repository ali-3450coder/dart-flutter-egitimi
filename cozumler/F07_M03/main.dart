void main() {
  const rounds = 1000;
  var oneRound = 0;
  for (var value = 1; value <= 10000; value++) {
    oneRound += value % 97;
  }
  final result = oneRound * rounds;
  if (result != 479613000) throw StateError('sonuç yanlış');
  print('sonuç: $result');
}
