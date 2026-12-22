# F16_M04 yönlendirmeli uygulama çözümü

`lib/main.dart` içinde `widget.simulateWork()` yalnız `mode == RunMode.baseline` iken çağrılır. Animasyon süresi, hareket yolu, renkli kare ve iki modun işaret olayı korunur. Böylece profile karşılaştırması değişen UI yüküne odaklanır.

Bu dizinde `flutter pub get --offline` ve `flutter test --no-pub --reporter=expanded` çalıştır. Widget testi hafif koşudaki iş çağrısı sayısını kontrol eder. Gerçek süreleri aynı hedefte profile koşusuyla ölç. İki eşiğin uygulandığı bağımsız ödevi kendi [[CALISMA_DUZENI|çalışma kopyanda]] yap.
