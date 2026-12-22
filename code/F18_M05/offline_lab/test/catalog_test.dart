import 'package:flutter_test/flutter_test.dart';
import 'package:offline_lab/catalog.dart';

void main() {
  test('Ağ hatasında saklanan başlık okunur', () async {
    final catalog = Catalog(
      fetch: () async => throw StateError('Ağ yok'),
      read: () => 'Dart',
      write: (_) => fail('Başarısız istek önbelleği değiştirdi'),
    );
    expect(await catalog.load(), 'Saklanan: Dart');
  });

  test('Ağ hatasında boş önbellek veri üretmez', () async {
    final catalog = Catalog(
      fetch: () async => throw StateError('Ağ yok'),
      read: () => null,
      write: (_) => fail('Başarısız istek önbelleği değiştirdi'),
    );
    expect(await catalog.load(), 'Veri yok');
  });

  test('Güncel başlık yerel kaydı değiştirir', () async {
    var stored = 'Eski';
    final catalog = Catalog(
      fetch: () async => 'Dart',
      read: () => fail('Başarılı istekte eski kayıt okundu'),
      write: (value) => stored = value,
    );
    expect(await catalog.load(), 'Sunucu: Dart');
    expect(stored, 'Dart');
  });

  test('Yazma hatasında güncel başlık gösterilir', () async {
    final catalog = Catalog(
      fetch: () async => 'Dart',
      read: () => fail('Yazma hatası ağ hatası sayıldı'),
      write: (_) => throw StateError('Kota'),
    );
    expect(await catalog.load(), 'Sunucu: Dart (yerel kayıt başarısız)');
  });
}
