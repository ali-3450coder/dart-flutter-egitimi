import 'outcome.dart';

void main() {
  var checked = 0;
  for (var accepted = 0; accepted <= 2; accepted++) {
    for (var rejected = 0; rejected <= 2; rejected++) {
      final clean = outcomeExit(
        accepted: accepted,
        rejected: rejected,
        fatal: false,
      );
      final fatal = outcomeExit(
        accepted: accepted,
        rejected: rejected,
        fatal: true,
      );
      // Bağımsız sınıflar: temiz, kısmi ve ölümcül sonuç kümeleri.
      if (rejected == 0 && clean != 0) throw StateError('temiz sınıf');
      if (rejected > 0 && clean != 1) throw StateError('kısmi sınıf');
      if (fatal != 3) throw StateError('ölümcül öncelik');
      checked += 2;
    }
  }
  for (final values in [
    [-1, 0],
    [0, -1],
    [-1, -1],
  ]) {
    try {
      outcomeExit(accepted: values[0], rejected: values[1], fatal: true);
      throw StateError('geçersiz iç durum ölümcül bayrakla gizlendi');
    } on ArgumentError catch (error) {
      if (error.message != 'sayaç negatif olamaz') rethrow;
    }
  }
  print('RISK: $checked sonuç; 3 geçersiz iç durum reddedildi');
}
