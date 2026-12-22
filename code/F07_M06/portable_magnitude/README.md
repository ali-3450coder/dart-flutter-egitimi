# portable_magnitude

Yerel, yayınlanmayan eğitim paketi. Tek giriş lib/portable_magnitude.dart; lib/src uygulama ayrıntısıdır. magnitude(int), -1000000..1000000 dahil aralıkta mutlak int değer döndürür; dışında RangeError. Sıfır0 döner, girdi clamp edilmez. platformName native/js/unsupported tanısıdır; schemaVersion üretilen protokol sürümünü bildirir.

SDK: >=3.13.4 <4.0.0. Kurulu3.13.4 ile Windows native ve Dart→JS/Node doğrulanır; bu aralıktaki tüm SDK'lar ve browser DOM davranışı test edilmiş değildir. JS adaptörü global Math.abs ister. Gerçek tarayıcı/DOM veya Wasm koşum kanıtı yoktur. Desteklenmeyen hedef stub UnsupportedError verir.

## Kullanım örneği

Kaynak example/main.dart ile birebir:

<!-- ornek:R01 -->
```dart
import 'package:portable_magnitude/portable_magnitude.dart';

void main() {
  print('hedef: $platformName; şema: $schemaVersion');
  print('magnitude(-7): ${magnitude(-7)}');
}
```

### R01 — Satır çözümü

Import public cepheden yalnız dış sözleşmeyi alır. main platform/şema tanısını ve magnitude(-7) sonucunu yazdırır; iç adaptörü doğrudan import etmez. String interpolation değerleri çıktı metnine yerleştirir.

### R01 — Gözlem

Paket kökünde dart example/main.dart native hedef ve sonuç7 verir. Aynı kaynak JS'e derlenip Node'da yürütüldüğünde js hedef ve sonuç7 verir; iki koşumu `check.py execution` ile kendin doğrula. Browser kanıtı sayılmaz.

## Yerel doğrulama

Paket kökünde dart pub get --offline; dart test/contract.dart; dart tool/generate.dart --check. tool/schema.json üretimin girdisidir. dart tool/generate.dart çıktıyı yeniler; --check yalnız farkı denetler. Generated dosyayı elle düzenleme. Dış bağımlılık yoktur. Bu eğitimde pubspec.lock kanıta dahil saklanır; gerçek library dağıtımında tüketici kendi çözümünü yapar ve lock yayımlanacak dosyalardan hariçtir.

## Yayın hazırlığı sınırı

publish_to: none yayını engeller ve bu örnekte korunur. LICENSE MIT metnidir; gerçek yayın öncesi yazar/dağıtım hakları, paket adı, destek matrisi, metadata, dosya listesi ve SDK minimumu sahip tarafından doğrulanmalıdır. CHANGELOG 1.0.0 yerel sürümdür. Bu eğitim dart pub publish veya --dry-run çalıştırmaz; registry doğrulaması/hesap/yükleme kanıtı yoktur. Gerçek yayın için ayrı yetki ve pub doğrulaması gerekir.
