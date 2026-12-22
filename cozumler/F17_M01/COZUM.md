# F17_M01 yönlendirmeli uygulama çözümü

`android/app/build.gradle.kts` içinde `applicationId` geçerli `com.example.gradle_lab_app` değerini alır. Kotlin Activity ve namespace `com.example.gradle_lab` kalır. Başlangıçtaki tire kaynak bağlama aşamasında geçersiz package oluşturuyordu.

Bu dizinde `flutter pub get --offline` ve `flutter build apk --debug --target-platform=android-x64 --no-pub` çalıştır. `app-debug.apk` içindeki package ve Activity değerlerini SDK Build Tools içindeki `aapt2.exe dump badging` ile doğrula. Bağımsız ödev için farklı kimliği kendi [[CALISMA_DUZENI|çalışma kopyanda]] dene.
