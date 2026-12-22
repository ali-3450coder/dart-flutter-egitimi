@pragma('vm:never-inline')
int repeatedScan(int rounds) {
  if (rounds < 0) throw RangeError.range(rounds, 0, null, 'rounds');
  var result = 0;
  for (var round = 0; round < rounds; round++) {
    for (var value = 1; value <= 10000; value++) {
      result += value % 97;
    }
  }
  return result;
}

int reuseScan(int rounds) {
  if (rounds < 0) throw RangeError.range(rounds, 0, null, 'rounds');
  var oneRound = 0;
  for (var value = 1; value <= 10000; value++) {
    oneRound += value % 97;
  }
  return oneRound * rounds;
}
