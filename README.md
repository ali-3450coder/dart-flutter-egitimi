<p align="center">
  <img src="assets/hero-3d.svg" alt="Dart ve Flutter Eğitimi — 3D Çoklu Platform Uygulama Mimarisi" width="100%" />
</p>

<p align="center">
  <strong>Sıfırdan Üretim Seviyesine — 28 Faz, 220 Ders ve 4 Gerçek Proje ile Uygulamalı Dart &amp; Flutter Müfredatı</strong><br />
  Hazırlayan: <strong>ali-3450coder</strong>
</p>

<p align="center">
  <a href="DART_FLUTTER_ANASAYFA.md"><strong>🏠 Ana Sayfa</strong></a> ·
  <a href="OGRENME_HARITASI.md"><strong>🗺️ Öğrenme Haritası</strong></a> ·
  <a href="modules/F00_M00.md"><strong>🚀 İlk Ders (F00_M00)</strong></a> ·
  <a href="ogrenci/CALISMA_DUZENI.md"><strong>⚙️ Çalışma Düzeni</strong></a> ·
  <a href="projeler/"><strong>🧩 Projeler</strong></a>
</p>

<p align="center"><img src="assets/divider.svg" alt="" width="100%" /></p>

## Hızlı Bakış

| Metrik | Değer |
|---|---|
| **Kapsam** | **28 faz · 220 ders** (her derste çalışan örnek, hata laboratuvarı, alıştırma ve çözüm) |
| **Gerçek Projeler** | **LogScope CLI** (`code/F08_M06/`) · **FieldLab** · **SentinelDesk** · **ChainLens** |
| **Doğrulanan SDK** | **Flutter 3.47.5** / **Dart 3.13.4** · Python 3.11+ · Node.js *(yalnız F18 web)* |
| **Biçim** | Her ders **12 bölümlü** sabit yapı · **Obsidian uyumlu** · düz Markdown'da da okunur |
| **Lisans** | Kod: [MIT](LICENSE) · İçerik: [CC BY-SA 4.0](LICENSE-CONTENT.md) · **© 2026 ali-3450coder** |

## İçerik Yol Haritası

| Fazlar | Odak Alanı |
|---|---|
| **F00–F08** | **Dart dili:** kurulum, tipler ve null safety, koleksiyonlar, fonksiyonlar, nesne modeli, hata/dosya/paket mühendisliği, asenkronluk, performans, **LogScope CLI** projesi |
| **F09–F15** | **Flutter temeli:** çalışma modeli, yerleşim, etkileşim ve gezinme, durum yönetimi, kalıcı veri, ağ ve kimlik doğrulama, test ve erişilebilirlik |
| **F16–F20** | **Platform mühendisliği:** ileri arayüz/performans, Android, web, Windows masaüstü, Linux/macOS/iOS |
| **F21–F27** | **Uzmanlık ve ürün:** güvenlik, AI entegrasyonu, kriptografi, ileri backend; **FieldLab**, **SentinelDesk** ve **ChainLens** projeleri |

> Her ders aynı **12 bölümlü** yapıyı izler: amaç ve kabul ölçütü, önkoşullar, zihinsel model, açıklamalı çalışan örnekler, arka planda ne olduğu, hata laboratuvarı, küçük uygulama, bağımsız ödev, güvenlik ve mühendislik kararı, doğrulama, kavram bağlantıları ve öğrenci kontrolü.

<p align="center"><img src="assets/divider.svg" alt="" width="100%" /></p>

## Başlangıç ve Gereksinimler

1. Depoyu indir ve klasörü [Obsidian](https://obsidian.md) kasası olarak aç (isteğe bağlı; düz Markdown olarak da okunur).
2. Giriş sayfası: [DART_FLUTTER_ANASAYFA.md](DART_FLUTTER_ANASAYFA.md). İlk ders: [modules/F00_M00.md](modules/F00_M00.md) (SDK, Git ve editör kurulumu).
3. Çalışmaya başlamadan önce [ogrenci/CALISMA_DUZENI.md](ogrenci/CALISMA_DUZENI.md) dosyasını oku: alıştırmalar `ogrenci/calisma/` altına kopyalanarak yapılır, özgün dosyalar değiştirilmez.

- **Flutter SDK** (Dart dahil) — Flutter 3.47.5 / Dart 3.13.4 ile doğrulandı.
- **Python 3.11+** — doğrulama betikleri (`verify.py`, `check.py`, `flutter_check.py`) için.
- **Node.js** — yalnız F18 web derslerindeki yerel sunucu örnekleri için.
- Platform derslerinde ilgili araç zinciri: Android SDK, Visual Studio C++ (Windows), Linux/macOS/iOS ortamları.

Paket bağımlılıkları depoda yoktur; ilk kullanışta `dart pub get` veya `flutter pub get` çalıştır. SDK özel konumdaysa `DART_BIN` ve `FLUTTER_BIN` ortam değişkenlerini ayarla (ayrıntı: `ogrenci/CALISMA_DUZENI.md`).

## Klasör Yapısı

| Klasör | İçerik |
|---|---|
| [`modules/`](modules/) | 220 ders |
| [`mufredat/`](mufredat/) | Faz özetleri ve `index.json` (modül sırası ve önkoşullar) |
| [`MOC/`](MOC/), [`kavramlar/`](kavramlar/) | Kavram haritaları ve kavram notları |
| [`code/`](code/) | Derslerin çalışan referans örnekleri ve testleri |
| [`exercises/`](exercises/) | Alıştırma başlangıçları (bilerek eksik veya hatalı bırakılmıştır) |
| [`cozumler/`](cozumler/) | Karşılaştırma çözümleri ve açıklamaları |
| [`projeler/`](projeler/) | FieldLab, SentinelDesk, ChainLens *(LogScope: `code/F08_M06/`)* |
| [`ogrenci/`](ogrenci/) | Çalışma düzeni, değerlendirme ölçütleri, ilerleme tablosu |
| [`kaynaklar/`](kaynaklar/) | Resmî kaynaklar ve üçüncü taraf lisans metinleri |

## Bilinmesi Gerekenler

- `exercises/` altındaki bazı testlerin başarısız olması beklenir; dersin görevi onları geçirmektir.
- `code/F14_M01` ve kopyalarındaki `.pem` dosyaları yalnız yerel TLS dersine ait **test** sertifikalarıdır; gerçek bir sistemde kullanma.
- Gerçek cihaz gerektiren adımlar (Android/iOS/macOS) yalnız o cihazda doğrulanmış sayılır; dersler bunu açıkça belirtir.

<p align="center"><img src="assets/divider.svg" alt="" width="100%" /></p>

## Lisans ve Katkı

Telif hakkı © 2026 **ali-3450coder**.

- Kod (`code/`, `exercises/`, `cozumler/`, `projeler/`, `yardimcilar/`, betikler): [MIT](LICENSE)
- Ders metinleri ve diğer eğitim içeriği (`modules/`, `mufredat/`, `kavramlar/`, `MOC/`, `ogrenci/`, kılavuzlar): [CC BY-SA 4.0](LICENSE-CONTENT.md)
- Üçüncü taraf bileşenler kendi lisanslarıyla dağıtılır: `kaynaklar/lisanslar/` ve ilgili klasörlerdeki lisans dosyaları (ör. Roboto yazı tipi, Apache 2.0).

Hata bildirimi ve düzeltmeler memnuniyetle karşılanır. Bir ders değiştirildiğinde 12 bölümlü yapıyı koru, kod örneklerinin çıktısını gerçekten çalıştırarak al ve ilgili `verify.py` / test komutunu geçir.
