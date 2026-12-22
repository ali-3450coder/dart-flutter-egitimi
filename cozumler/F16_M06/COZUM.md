# F16_M06 yönlendirmeli uygulama çözümü

`ImageSubscription.close` içinde `stream.removeListener(listener)` çağrılır. Başlangıç yalnız uygulamanın bağlanma bayrağını false yapar. Bu işlem akıştaki callback'i çıkarmaz.

Bu dizinde `flutter pub get --offline` ve `flutter test --no-pub --reporter=expanded` çalıştır. Cache anahtarı testi aynı çözümleme seçiminin eşit anahtar ürettiğini gösterir. Dinleyici testi akıştaki gerçek bağı denetler. İkinci kapatmanın ek işlem yapmaması güvenli temizliği kolaylaştırır.
