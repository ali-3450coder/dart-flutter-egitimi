# Mühendislik portföyü

Giriş: [[DART_FLUTTER_ANASAYFA]] · Harita: [[OGRENME_HARITASI]]

## P1 — LogScope / Dart CLI (F08)

İşletim belgesi: [[code/F08_M06/README|README]].

Yerel JSONL olay kayıtlarını akış halinde okuyup doğrulayan, filtreleyen ve raporlayan araç. Kazanımlar: algoritma, dosya IO, asenkron veri akışı, savunmacı ayrıştırma, test, paketleme. Bozuk kayıtları sessizce yutmaz; kısmi başarıyı raporlar. Sınırlar: yalnız proje fixture'ları; gerçek sistem loglarını izinsiz toplamaz.

Kabul: temiz/bozuk/büyük dosya, eksik yol, Türkçe içerik, deterministik rapor, CLI çıkış kodları, belleği ölçen benchmark, temiz kurulum kılavuzu.

## P2 — FieldLab / çevrimdışı mühendislik defteri (F25)

İşletim belgeleri: [[projeler/FieldLab/README|README]] · [[projeler/FieldLab/TESLIM|TESLIM]].

Lab notu, görev, deney sonucu ve kanıt dosyalarını yöneten Flutter uygulaması. Kazanımlar: UX, SQL, migration, offline-first, repository, erişilebilirlik, veri aktarımı ve senkronizasyon çatışmaları. Uygulama sonraki alan laboratuvarlarının defteri olarak kullanılabilir.

Kabul: internet olmadan temel kullanım, kapatıp açınca veri korunması, migration testi, bozuk import'ta geri dönüş, yedek geri yükleme, dar/geniş ekran ve klavye senaryosu.

## P3 — Sentinel Desk / AI destekli olay inceleme (F26)

İşletim belgeleri: [[projeler/SentinelDesk/README|README]] · [[projeler/SentinelDesk/TESLIM|TESLIM]].

P1 raporlarını yerel Dart backend üzerinden sunan, Flutter'da olayları ilişkilendiren ve kaynağı gösterilen AI açıklamalarını görüntüleyen ürün. Kazanımlar: API, kimlik/yetki, veritabanı, ağ hataları, AI çıktı doğrulaması, gözlemlenebilirlik ve savunmacı güvenlik. AI analiz yardımcısıdır; kendiliğinden sistem komutu çalıştırmaz.

Kabul: yerel fake AI ile tam çalışma, yetkisiz erişim testi, kesilen akış ve tekrar deneme, hassas bilgi maskeleme, birim/widget/entegrasyon testleri, ölçülü performans raporu. Gerçek servis isteğe bağlıdır; anahtar istemciye gömülmez.

## P4 — ChainLens / salt okunur blockchain gözlemcisi (F27)

İşletim belgeleri: [[projeler/ChainLens/README|README]] · [[projeler/ChainLens/TESLIM|TESLIM]].

Yerel fake JSON-RPC ile blok, işlem ve cüzdan görünümü. Kazanımlar: protokol sözleşmesi, büyük sayı ve byte işleme, veri kökeni, finality/reorg ve stale cache. Gerçek para/seed gerekmez. İmza eğitimi yalnız izole test verisidir; gerçek ağa otomatik işlem gönderilmez.

Kabul: ağ kimliği uyuşmazlığı, RPC hatası, reorg, gecikmiş veri, hassas bilgi göstermeme, bağımsız özellik ekleme ve teknik savunma.

## Her projenin teslimi

Gereksinim ve kabul ölçütleri → mimari karar kayıtları → küçük dikey dilimler → test/ölçüm → yerel release → kurulum/bakım rehberi. Portföy yalnız ekran görüntüsü değildir: çalışan kod, test, hata günlüğü, tehdit modeli, lisans/bağımlılık listesi ve devralınabilir belgeler içerir.

Çözümler üretici tarafından `cozumler/` altında tutulur; modül sonunda bağımsız görevin çözümü otomatik açılmaz.
