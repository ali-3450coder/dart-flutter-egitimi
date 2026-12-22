---
tip: kavram
---

# Flutter web derleme hedefi ve renderer

İlk uygulama [[F18_M01]]. · İlgili: [[Flutter_Web_URL_Gecmisi_ve_Hosting_Fallback]] (derleme hedefi seçiminin barındırma/URL stratejisiyle devamı)

- Dart hedefi uygulamanın çalıştırılan kod biçimidir. Uygulama giriş dosyası `main.dart.js` veya `main.dart.wasm` olur.
- Renderer Flutter sahnesini tarayıcıda çizer. CanvasKit kendi Wasm dosyasını JavaScript uygulamasıyla yükleyebilir. Skwasm bu modülde Wasm uygulama girişine eşlik eder.
- `--wasm` derlemesi JavaScript alternatifi de taşır. Loader başlangıçta uygun adayı seçer. Tarayıcı motoru ve özellik desteği SDK sürümüne göre kontrol edilir.
- `dart:js_interop` her iki web derleme hedefinden JavaScript API'sine erişim sağlar. Platforma bağlı uygulamayı koşullu içe aktarma ile ayır.
- Çalışma kanıtı için giriş isteği, renderer isteği ve arayüz etkileşimini aynı koşuda kaydet.
