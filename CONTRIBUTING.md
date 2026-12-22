# Katkı Rehberi

Ders düzeltmeleri, test iyileştirmeleri, sürüm güncellemeleri ve dokümantasyon katkıları için Issue veya Pull Request açabilirsiniz.

## Hızlı Kurallar

1. **Biçim:** Tüm dosyaları **UTF-8 (BOM'suz)** ve **LF** satır sonuyla saklayın (`.gitattributes` bunu korur).
2. **Ders Yapısı:** `modules/` altındaki bir dersi güncellerken mevcut **12 bölümlü yapıyı** koruyun.
3. **Alıştırma ve Çözüm Senkronizasyonu:** `code/`, `exercises/`, `cozumler/` veya `projeler/` altındaki bir çıktıyı/fixture dosyasını değiştirirseniz ilgili test ve modül metnindeki beklenen çıktıyı/hash değerini aynı anda güncelleyin.
4. **Doğrulama:** Değişiklikle ilişkili `verify.py`, `check.py`, `dart test` veya `flutter test` komutunu gerçekten çalıştırın ve sonucu PR açıklamasında belirtin. Cihaz gerektiren (Android/iOS/macOS) adımlarda test edemediğiniz ortamı açıkça yazın.
5. **Hijyen:** `.dart_tool/`, `build/`, `pubspec.lock` dışı geçici önbellekler, kişisel yollar veya gerçek anahtar/sertifikalar eklemeyin.

## Lisans

Pull Request göndererek katkılarınızın **MIT** (kod ve betikler — `LICENSE`) ve **CC BY-SA 4.0** (ders metinleri — `LICENSE-CONTENT.md`) lisanslarıyla paylaşılmasını kabul etmiş olursunuz.
