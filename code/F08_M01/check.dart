import 'outcome.dart';
import 'wrong.dart';

void expectEqual(int actual, int expected, String label) {
  if (actual != expected) {
    throw StateError('$label: beklenen=$expected gerçek=$actual');
  }
}

void main() {
  try {
    expectEqual(wrongExit(2, 1), 1, 'kısmi başarı');
    throw StateError('kusur yakalanmadı');
  } on StateError catch (error) {
    if (error.message != 'kısmi başarı: beklenen=1 gerçek=0') rethrow;
    print('RED: $error');
  }
  expectEqual(outcomeExit(accepted: 2, rejected: 1, fatal: false), 1, 'R02');
  expectEqual(outcomeExit(accepted: 0, rejected: 0, fatal: false), 0, 'boş');
  expectEqual(outcomeExit(accepted: 3, rejected: 0, fatal: false), 0, 'R01');
  expectEqual(
    outcomeExit(accepted: 0, rejected: 3, fatal: false),
    1,
    'tümü ret',
  );
  expectEqual(outcomeExit(accepted: 2, rejected: 1, fatal: true), 3, 'R03');
  expectEqual(outcomeExit(accepted: 0, rejected: 0, fatal: true), 3, 'R03 boş');
  for (final values in [
    [-1, 0],
    [0, -1],
  ]) {
    try {
      outcomeExit(accepted: values[0], rejected: values[1], fatal: false);
      throw StateError('negatif sayaç kabul edildi');
    } on ArgumentError catch (error) {
      if (error.message != 'sayaç negatif olamaz') rethrow;
    }
  }
  print('GREEN: 6 sonuç ve 2 negatif sayaç senaryosu');
}
