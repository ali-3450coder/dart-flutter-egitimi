import 'package:crypto_lab/crypto_lab.dart';
import 'package:test/test.dart';

void main() {
  test(
    'abc baytlarının SHA-256 özeti, hash_demo.py ile aynı hex digest\'i üretir',
    () {
      // code/F23_M01/hash_demo.py satır 5 ile aynı girdi (b"abc") ve aynı
      // beklenen hex digest; Python hashlib ile Dart package:crypto'nun
      // aynı girdide aynı özeti ürettiğini gösterir.
      expect(
        sha256Hex('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    },
  );

  test('değişen bir bayt özet değerini değiştirir', () {
    // hash_demo.py satır 6 ile aynı karşılaştırma: 'abc' ve 'abd' farklı özet.
    expect(sha256Hex('abd'), isNot(sha256Hex('abc')));
  });

  test('aynı metin her çalıştırmada aynı özeti üretir', () {
    expect(sha256Hex('çay'), sha256Hex('çay'));
  });

  test('UTF-8 çok baytlı girdi de 64 onaltılık karakterlik özete sığar', () {
    // F23_M01 E01 örneğindeki 'çay' metni (dart:convert utf8.encode ile
    // çoklu bayt üretir); SHA-256 çıktısı her zaman 32 bayt / 64 hex karakterdir.
    final digest = sha256Hex('çay');
    expect(digest, hasLength(64));
    expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(digest), isTrue);
  });

  test('boş metin de sabit uzunlukta bir özet üretir', () {
    expect(sha256Hex(''), hasLength(64));
  });
}
