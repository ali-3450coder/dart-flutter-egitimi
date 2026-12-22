# F16_M07 yönlendirmeli uygulama çözümü

`stopEvents` etkin aboneliği saklar ve `await active.cancel()` ile kapatır. Durum metnini değiştirmek yerel aboneliği iptal etmez. EventChannel son dinleyici ayrılırken Android'e cancel iletir. Kotlin planlanmış işi siler ve sink'i bırakır.

Bu dizinde `flutter pub get --offline` ve `flutter test --no-pub --reporter=expanded` çalıştır. Host testi iptal callback'ini sayar. Gerçek Android doğrulaması Kotlin native izindeki cancel ve takip eden sessizlik penceresiyle yapılır.
