# Sentinel Desk yerel ürün kurulumu

Gerekli ortam: mevcut uyumlu Dart/Flutter SDK, Python 3.11+ ve Flutter test paketleri. Flutter paket çözümü `app/pubspec.lock` ile sabittir. Bu teslim, kurulu mevcut SDK'yı yükseltmez; internet kullanan dağıtımlar ve güncel güvenlik kabulü proje kapanış raporuna tabidir.

## Test

proje kökünde aşağıdaki komutları çalıştır:

```powershell
python -X utf8 -B projeler/SentinelDesk/product_check.py python
python -X utf8 -B projeler/SentinelDesk/product_check.py backend
python -X utf8 -B projeler/SentinelDesk/product_check.py pubget
python -X utf8 -B projeler/SentinelDesk/product_check.py analyze
python -X utf8 -B projeler/SentinelDesk/product_check.py format
python -X utf8 -B projeler/SentinelDesk/product_check.py test
```

Araçlar PATH'te bulunamazsa yalnız mevcut yürütülebilir dosyaları `DART_BIN`, `FLUTTER_BIN`, `PYTHON_BIN` süreç ortam değişkenleriyle göster. `FLUTTER_BIN` Flutter betiğinin tam yolu, `DART_BIN` doğrudan Dart executable olabilir. Yeni global kurulum veya PATH değişikliği gerekmez. Windows `.bat` Dart keşfinde yardımcı, aynı SDK içindeki mevcut `cache/dart-sdk/bin/dart.exe` yolunu kullanır.

`backend.dart` artık LogScope doğrulayıcısının (`events.dart`, `failure.dart`) kendi kopyasını taşır; `projeler/SentinelDesk` klasörü depo dışına kopyalandığında da bağımsız çalışır. Tek istisna `test_import_logscope.py`: bu, SentinelDesk'in LogScope'un **gerçek, değiştirilmemiş** CLI çıktısını doğru içe aktardığını doğrulayan kasıtlı bir kapsayıcı-ötesi entegrasyon testidir ve `code/F08_M06`'nın (P1) tam proje ağacında bulunmasını gerektirir — bu, SentinelDesk'in kendi teslim bağımsızlığının bir istisnası değil, iki capstone arasındaki entegrasyonun kasıtlı kanıtıdır. `.dart_tool`, `build`, veritabanı ve tokenlar kaynak teslimi değildir. Testte yeni SQLite dosyaları app'in `.dart_tool/product-tests` alanında oluşturulup kaldırılır. Eski testler kendi geçici dizinlerini kullanabilir.

## Elle çalıştırma — yalnız kendi yerel kopyanda

proje kökünden `projeler/SentinelDesk` dizinine geç. Veritabanı dizininin erişimini işletim sistemi hesabınla sınırla. Bu örnek `.local` çalışma dizinini kullanır; mevcut öğrenci dosyasının üstüne yazma.

```powershell
New-Item -ItemType Directory -Path .local -Force
$p3AdminToken = python -X utf8 -B product_store.py .local/events.sqlite provision admin ops
$p3AnalystToken = python -X utf8 -B product_store.py .local/events.sqlite provision analyst ops
```

İkinci terminalde aynı `projeler/SentinelDesk` dizinine geç ve `dart backend.dart .local/events.sqlite 8765` komutuyla backend'i açık tut. İlk terminale dönüp aşağıdaki isteği yap; token değişkenleri burada bellektedir. Token üreticisi stdout'a yalnız bir kez token verir; bunu rapora, ekran görüntüsüne veya repoya koyma.

```powershell
Invoke-RestMethod -Method Post -Uri http://127.0.0.1:8765/import -Headers @{Authorization="Bearer $p3AdminToken"}
```

Beklenen `{ imported: 4 }`. Aynı sabit fixture yeniden alınırsa duplicate olay oluşmaz. Kendi takımındaki olayları okumak için `GET /events`, açıklama için `GET /explanation` kullanılır. Admin dahil her kimlik yalnız atandığı takımın olaylarını görür; adminin aktarım yetkisi diğer takımın okuma izni değildir.

Flutter `app` dizininden, mevcut hedef runner'ı olan ayrı çalışma kopyasında uygulamayı çalıştır. Backend adresi `http://127.0.0.1:8765`, token alanı analyst tokenı olmalıdır. UI kayıtları ve kaynak kimlikli tamamlanmış fake AI açıklamasını gösterir. Backend'i Ctrl+C ile durdur. Bir tokenı iptal etmek için güvenli oturum belleğindeki değerini standart girdiye aktar:

```powershell
$p3AnalystToken | python -X utf8 -B product_store.py .local/events.sqlite revoke
Remove-Variable p3AdminToken,p3AnalystToken
```

İptal edilen tokenla sonraki istek 403 verir. Backend'i aynı SQLite dosyasıyla yeniden açınca kimlikler, roller, iptal durumu ve olaylar korunur. Veritabanı erişimini kaybedersen öğretim verisini yeni dosyada yeniden üret; üretim kurtarma sistemi olduğu iddia edilmez.

## Testte hata üretimi

Backend üçüncü isteğe bağlı argümanı `none`, `interrupt_once`, `interrupt_always`, `foreign`, `slow`, `oversize`, `frames` olabilir. Bunlar yalnız yerel fake provider test davranışıdır; HTTP istemcisi provider modunu seçemez. `interrupt_once` ilk açıklamada sadece ara çerçeve üretir, ikinci salt-okuma çağrısında tamamlar. `foreign` izinli olmayan kaynak üretimini backend'de reddeder. UI başarısızlıkta eski/kısmi cevabı gizler.

## Dağıtım ve güvenlik sınırı

Bu bir yerel kaynak teslimidir. Paketli native uygulama/temiz cihaz kabulü yapılmadan kurulabilir ürün diye sunulmaz. Loopback HTTP şifresizdir; güvenilir olmayan yerel kullanıcı, proxy, OS veya DB yazma yetkisi tehdit modelinin dışındadır. Gerçek TLS, uzaktan kimlik yönetimi, çok kullanıcılı servis, genel log alımı ve gerçek AI entegrasyonu ayrıca tasarım/kabul gerektirir. Lisans kararı ve binary SBOM açıktır. Gerçek para, hesap veya dış servis kullanılmaz.
