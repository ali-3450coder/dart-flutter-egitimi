# F11_M01 küçük uygulama çözümü

Önce [[F11_M01]] küçük uygulamasını öğrenci kopyanda dene. Bu dizindeki lib/main.dart
iki TODO'nun ayrı çözümüdür; bağımsız Paket onayı ödevinin çözümü değildir.
performAction içinde requestFocus tap sonrası klavye hedefini karta taşır. handleKey kabul edilen
KeyDownEvent'te performAction çağırıp handled döndürür; diğer olayları ignored bırakır.
Aynı test başlangıçta RED, bu pakette GREEN beklenir. Ayrı callback içine sayaç kopyalamak yerine
tek performAction kullanmak pointer/keyboard davranışının ayrışmasını önler. Hazır FilledButton
alternatifi daha az erişilebilirlik kodu gerektirir; bu deney özel kontrolün maliyetini gösterir.
Çalışma dizini cozumler/F11_M01: flutter pub get --offline; flutter test --no-pub.
