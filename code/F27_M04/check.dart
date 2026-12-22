import 'main.dart';

void main() {
  const cases = [
    (
      (
        networkVerified: false,
        storageMatched: false,
        readAllowed: false,
        citedSourceVisible: false,
      ),
      'ağ uyuşmazlığı',
    ),
    (
      (
        networkVerified: true,
        storageMatched: false,
        readAllowed: true,
        citedSourceVisible: true,
      ),
      'kayıt uyuşmazlığı',
    ),
    (
      (
        networkVerified: true,
        storageMatched: true,
        readAllowed: false,
        citedSourceVisible: true,
      ),
      'okuma reddedildi',
    ),
    (
      (
        networkVerified: true,
        storageMatched: true,
        readAllowed: true,
        citedSourceVisible: false,
      ),
      'açıklama gösterilmez',
    ),
    (
      (
        networkVerified: true,
        storageMatched: true,
        readAllowed: true,
        citedSourceVisible: true,
      ),
      'kaynaklı açıklama gösterilebilir',
    ),
  ];
  for (final (input, expected) in cases) {
    if (decide(input) != expected) throw StateError('Karar uyuşmadı.');
  }
  print('Dört sınır ve başarı doğrulandı.');
}
