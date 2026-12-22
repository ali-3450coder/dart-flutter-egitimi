# F18_M01 — Küçük uygulamanın çözümü

`targetLabel` önce `isWasm` değerine bakar. Wasm web uygulamasında `isWeb` de true olduğu için JavaScript etiketi ancak Wasm koşulu false iken seçilir. Yerel hedefte iki değer de false olduğundan son dönüş çalışır. Koşullu bir ifade de aynı önceliği uygulayabilir. Ayrı dönüşler burada testteki üç yolu doğrudan takip etmeyi kolaylaştırır.

Çalışma kopyanda önce `flutter pub get`, sonra `flutter test --no-pub --reporter=expanded` çalıştır. Yerel, JavaScript ve Wasm girdileri beklenen etiketi üretir. Dersi izleyerek web çıktılarını ayrı tarayıcı koşularında aç ve Network panelinden uygulama giriş dosyasını doğrula.
