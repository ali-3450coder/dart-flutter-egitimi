import 'package:flutter_test/flutter_test.dart';
import 'package:offline_lab/catalog.dart';

void main() {
  test('Ag hatasindan sonra read() de hata firlatirsa load() disari sizar', () {
    final catalog = Catalog(
      fetch: () async => throw StateError('Ağ yok'),
      read: () => throw StateError('Depolama erişimi reddedildi'),
      write: (_) => fail('write cagrilmamali'),
    );
    expect(catalog.load(), throwsStateError);
  });

  test('Ag basarili ama sonuc bos oldugunda load() geri gelen metni oldugu gibi yazar', () async {
    var stored = '';
    final catalog = Catalog(
      fetch: () async => '',
      read: () => fail('Başarılı istekte eski kayıt okundu'),
      write: (value) => stored = value,
    );
    expect(await catalog.load(), 'Sunucu: ');
    expect(stored, '');
  });
}
