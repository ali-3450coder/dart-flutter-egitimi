# F17_M06 — Sürüm kodu kesin olarak artsın

`lib/release_version.dart` içindeki karşılaştırma `candidateCode > previousCode` kullanır. Yeni kodu kabul eder, aynı ve daha düşük kodu reddeder. Kullanıcıya gösterilen sürüm etiketi bu karara katılmaz.

Bu dizinde `flutter pub get` ve `flutter test --no-pub --reporter=expanded` çalıştır. Testler yerel sürüm kararını ölçer. Dersin paketleme laboratuvarı APK imzasını ve AAB'nin `JarFile` yolundaki imza sonucunu ayrıca inceler.
