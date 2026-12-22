<p align="center">
  <img src="assets/hero-3d.svg" alt="Dart ve Flutter Eğitimi — 3D Çoklu Platform Uygulama Mimarisi" width="100%" />
</p>

<p align="center">
  <a href="DART_FLUTTER_ANASAYFA.md"><strong>🏠 Ana Sayfa</strong></a> &nbsp;•&nbsp;
  <a href="OGRENME_HARITASI.md"><strong>🗺️ Öğrenme Haritası</strong></a> &nbsp;•&nbsp;
  <a href="modules/F00_M00.md"><strong>🚀 İlk Ders (F00_M00)</strong></a> &nbsp;•&nbsp;
  <a href="ogrenci/CALISMA_DUZENI.md"><strong>⚙️ Çalışma Düzeni</strong></a> &nbsp;•&nbsp;
  <a href="projeler/"><strong>🧩 Projeler</strong></a>
</p>

<p align="center">
  <img src="assets/projects-showcase.svg" alt="4 Gerçek Dart ve Flutter Uygulama Projesi" width="100%" />
</p>

## 2×2 Müfredat Aşamaları (`28 Faz · 220 Ders`)

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>🎯 F00–F08 · Dart Dili Çekirdeği</h3>
      <p>Kurulum, tipler &amp; null safety, koleksiyonlar, fonksiyonlar, nesne modeli, hata/dosya/paket mühendisliği, asenkronluk, performans ve <strong>LogScope CLI</strong> (<code>code/F08_M06/</code>).</p>
    </td>
    <td width="50%" valign="top">
      <h3>🎨 F09–F15 · Flutter Temelleri</h3>
      <p>Çalışma modeli, yerleşim, etkileşim ve gezinme, durum yönetimi, kalıcı veri, ağ/kimlik doğrulama, test ve erişilebilirlik.</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🖥️ F16–F20 · Platform Mühendisliği</h3>
      <p>İleri arayüz ve performans optimizasyonu, Android, web, Windows masaüstü, Linux / macOS / iOS geliştirme akışları.</p>
    </td>
    <td width="50%" valign="top">
      <h3>🚀 F21–F27 · Uzmanlık ve Ürün</h3>
      <p>Güvenlik, AI entegrasyonu, kriptografi, ileri backend; <strong>FieldLab</strong>, <strong>SentinelDesk</strong> ve <strong>ChainLens</strong> projeleri.</p>
    </td>
  </tr>
</table>

<p align="center"><img src="assets/divider.svg" alt="" width="100%" /></p>

## Her Derste Standart 12 Bölümlü Akış

`1. Amaç & Ölçüt` → `2. Önkoşullar` → `3. Zihinsel Model` → `4. Çalışan Örnekler` → `5. Arka Plan` → `6. Hata Laboratuvarı` → `7. Küçük Uygulama` → `8. Bağımsız Ödev` → `9. Güvenlik & Karar` → `10. Doğrulama` → `11. Kavramlar` → `12. Kontrol`

## Başlangıç ve Gereksinimler

1. Depoyu indir ve isteğe bağlı olarak [Obsidian](https://obsidian.md) kasası olarak aç (düz Markdown olarak da okunur).
2. Giriş: [DART_FLUTTER_ANASAYFA.md](DART_FLUTTER_ANASAYFA.md) · İlk ders: [modules/F00_M00.md](modules/F00_M00.md) · Çalışma kopyanı `ogrenci/calisma/` altında tut ([ogrenci/CALISMA_DUZENI.md](ogrenci/CALISMA_DUZENI.md)).
3. **Araçlar:** Flutter SDK (Dart dahil — **Flutter 3.47.5 / Dart 3.13.4** ile doğrulandı) · **Python 3.11+** (`verify.py`, `check.py`, `flutter_check.py`) · **Node.js** *(yalnız F18 web)*.

```bash
dart pub get      # veya flutter pub get (paketler depoda tutulmaz)
# Özel SDK konumu için: DART_BIN ve FLUTTER_BIN ortam değişkenlerini ayarla
```

<details>
<summary><strong>📂 Klasör Yapısı ve Önemli Notlar</strong></summary>

| Klasör | İçerik |
|---|---|
| [`modules/`](modules/) | 220 ders |
| [`mufredat/`](mufredat/) | Faz özetleri ve `index.json` (modül sırası ve önkoşullar) |
| [`MOC/`](MOC/), [`kavramlar/`](kavramlar/) | Kavram haritaları ve kavram notları |
| [`code/`](code/) | Çalışan referans örnekler ve testler |
| [`exercises/`](exercises/) | Alıştırma başlangıçları (bazı testlerin ilk başta başarısız olması beklenir) |
| [`cozumler/`](cozumler/) | Karşılaştırma çözümleri ve açıklamaları |
| [`projeler/`](projeler/) | FieldLab, SentinelDesk, ChainLens *(LogScope: `code/F08_M06/`)* |
| [`ogrenci/`](ogrenci/) | Çalışma düzeni, değerlendirme ölçütleri, ilerleme tablosu |
| [`kaynaklar/`](kaynaklar/) | Resmî kaynaklar ve üçüncü taraf lisans metinleri |

- `code/F14_M01` ve kopyalarındaki `.pem` dosyaları yalnız yerel TLS dersine ait **test** sertifikalarıdır; üretimde kullanma.
- Gerçek cihaz gerektiren adımlar (Android/iOS/macOS) yalnız o cihazda doğrulanmış sayılır.

</details>

<p align="center"><img src="assets/divider.svg" alt="" width="100%" /></p>

## Lisans, Katkı ve İletişim

Telif hakkı © 2026 **ali-3450coder** · Kod (`code/`, `exercises/`, `cozumler/`, `projeler/`, `yardimcilar/`, betikler): [MIT](LICENSE) · İçerik (`modules/`, `mufredat/`, `kavramlar/`, `MOC/`, `ogrenci/`, kılavuzlar): [CC BY-SA 4.0](LICENSE-CONTENT.md) · Üçüncü taraf lisanslar: `kaynaklar/lisanslar/` (ör. Roboto, Apache 2.0)

[CONTRIBUTING.md](CONTRIBUTING.md) · [SECURITY.md](SECURITY.md) · Soru ve hata bildirimi için **GitHub Issues / Discussions**.
