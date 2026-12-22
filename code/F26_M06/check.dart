import 'main.dart';

void main() {
  var calls = 0;
  final recovered = readSummary('eski', () => ++calls == 2 ? 'yeni' : null, 5);
  if (calls != 2 ||
      recovered != (status: 'live', value: 'yeni') ||
      readSummary('eski', () => null, 2) != (status: 'cached', value: 'eski') ||
      readSummary(null, () => null, 1) !=
          (status: 'unavailable', value: null)) {
    throw StateError('Geri dönüş sözleşmesi uyuşmadı.');
  }
  for (final limit in [0, 6]) {
    try {
      readSummary(null, () => throw StateError('Çağrı beklenmiyor.'), limit);
      throw StateError('Geçersiz deneme sayısı kabul edildi.');
    } on ArgumentError {
      // Sınır çağrıdan önce reddedildi.
    }
  }
  print('Canlı, önbellek ve erişilemiyor durumları doğrulandı.');
}
