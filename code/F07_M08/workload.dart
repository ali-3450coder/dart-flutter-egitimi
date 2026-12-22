import '../../cozumler/F07_M08/lab.dart';

@pragma('vm:never-inline')
int runLab(int rounds) {
  if (rounds < 0) throw RangeError.range(rounds, 0, null, 'rounds');
  final values = List<int>.generate(10000, (index) => index + 1);
  var result = 0;
  for (var round = 0; round < rounds; round++) {
    result += meanFloor(values);
  }
  return result;
}
