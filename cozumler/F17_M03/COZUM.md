# F17_M03 — İnceleme seçimini geri yükleme

`lib/main.dart` içindeki `_isReviewed` bir `RestorableBool(false)` nesnesidir. `restoreState` içinde `is_reviewed` anahtarına kaydedilir. Düğme `.value` değerini okur ve yeni seçimi aynı özellik üzerinden yazar. `dispose` hem sayacı hem seçimi temizler. Bu düzen aynı bölmedeki iki değeri bağımsız taşır. Büyük veya görevin ömrünü aşması gereken bir kayıt için kalıcı depolama kullanılır.

Çözüm dizininde `flutter pub get` ardından `flutter test --no-pub --reporter=expanded` çalıştır. İlk test iki sayacın davranışını, ikinci test açık seçimin geri geldiğini denetler. Bağımsız ödevdeki ikinci seçim öğrenciye bırakılmıştır.
