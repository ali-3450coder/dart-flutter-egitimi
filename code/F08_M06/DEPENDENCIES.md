# Bağımlılık ve bakım envanteri

Ürün: yalnız Dart SDK dart:io, dart:convert, dart:core; pub paketi yok,
pubspec/lock veya ağ çözümlemesi gerektirmez. AOT exe küçük Dart runtime içerir;
Dart SDK LICENSE kopyası DART_LICENSE.txt ile pakete alınır. SDK sürümü gerçek
benchmark JSON'unda, derleme hedefi Windows x64 olarak kaydedilir.

Geliştirme/kanıt: kurulu Dart SDK, Python3.11+ standart kütüphanesi; process_check
Windows kernel32 CreateFileW paylaşım-deneyi kullanır. Bunlar tüketici kurulumu
zorunluluğu değildir. Python/Dart güncellenmez; PATH ve registry değişmez.

Bakım: CLI v1 değişirse önce yeni sözleşme/ADR yaz; parser, alan, hata, yol,
limit testlerini yenile. fixture_source değişirse M05 parity kanıtı yeterli
olmaz: gerçek link regresyonu gerekir. Derleyici güncellemesinde yeni exe,
SHA256, ölçüm ve relocated kullanım kanıtı üret. ZIP hash imza veya güvenilir
indirme garantisi değildir; saldırgan ZIP+manifesti birlikte değiştirebilir.
