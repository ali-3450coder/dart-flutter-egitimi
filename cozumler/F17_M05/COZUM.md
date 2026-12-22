# F17_M05 — Demo adresini eşle

`endpointFor` fonksiyonu `demo` flavor'ına `https://demo.example.invalid` adresini bağlar. Aynı ortamın debug ve release varyantı bu adresi paylaşır. Bilinmeyen veya eksik değer null döndürür ve ekranda yapılandırma yok durumu gösterilir.

Çözüm dizininde `flutter pub get` ve `flutter test --no-pub --reporter=expanded` çalıştır. Gradle kaynak seçimini ve gerçek Flutter sabitlerini görmek için dersin APK matrisini kullan.
