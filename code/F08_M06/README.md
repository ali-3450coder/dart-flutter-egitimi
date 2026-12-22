# F08_M06 — Test, ölçüm ve yerel teslim milestone'u

Sabit sözleşme: `../F08_M01/LOGSCOPE_SOZLESMESI.md`. Ürün çekirdeği M05'ten
byte-birebir kopyadır; eski milestone'a import/yazım yok. `release_check.py`
CORE listesinin SHA256 eşitliğini koşumda zorunlu denetler. Değişmemiş çekirdeğin
sembolik-link davranışı M05'in gerçek link testine ve kapanış kanıtına dayanır;
M06 yeniden link oluşturduğunu iddia etmez. Çekirdek değişirse bu kanıt kapsamı
geçersizdir, gerçek link regresyonu yenilenir. Windows yetki engeli skip değildir.

## Kanıt ve gereksinim matrisi

| Gereksinim | M06 kanıtı | Korunan eski beceri |
|---|---|---|
| R01 temiz/Türkçe/boş/büyük | release_check contract, process_check | streaming/schema M03 |
| R02 kısmi/all-invalid | release_check partial ve25 bozuk; check | M04 tanı/sayaç |
| R03 fatal/eksik/yol/UTF8/IO | release_check; process_check sharing-denied; diagnostic_check | M04 error ownership, M05 sınır |
| R04 kullanım önceliği | release_check duplicate input; check open-call0 | M02 parser |
| R05 filtre | release_check error filtresi | M03 accepted filtre öncesi |
| R06 deterministik byte | release_check farklı cwd iki tekrar | M04 compact JSON+LF |
| R07 gizlilik | exact stdout/stderr; sentetik eposta/token; diagnostic_check | M05 aggregate/maskeleme |
| R08 bounded kaynak | process_check4095/4096/4097,10 MiB±1,100000±1; diagnostic_check1000 bozuk | M05 limitler |

`path_check ordinary`, `masking_check`, `check` ve `diagnostic_check` bu
milestone'un kopyasında da çalışır. M05 güncel bağımsız review/raporu eski
kaynağın gerçek link kanıtıdır; hash parity yeni paketin aynı politikayı
kullandığını gösterir. Bu eşleme lexical link testi veya yeni host link kanıtı
olarak adlandırılmaz. Ayrı saldırgan süreçle TOCTOU deneyi yapılmaz; garanti yok.

## Yerel release ve güven sınırları

`python -X utf8 code/F08_M06/release_check.py` proje kökünden çalışır.
Kurulu SDK ile AOT derler; `.dart_tool/release/logscope-windows-x64.zip` üretir.
Kaynak/artifact hash kümesine build/cache dahil değildir; script/belgeler ve
fixtures dahildir. Paket INSTALL,LICENSE,DART_LICENSE,DEPENDENCIES,SHA256,exe ve
sentetik fixtures içerir. SHA256 kendi kendini hashlemez; payload dosyalarını
listeler. ZIP bit düzeyi yeniden üretilebilirlik veya imza iddiası taşımaz.
Kalıcı ZIP her koşumda yeniden üretilir. Teslim ZIP'inin SHA256 değeri `release_check.py` çıktısındaki BENCHMARK_RAW nesnesinin
`release_zip_sha256` alanıdır.


ZIP yeni Türkçe/boşluklu klasöre açılır; her dosya hash'i doğrulanır. Gerçek exe
paket kökünden ve decoy fixtures içeren farklı cwd'den aynı raporu verir. Eski
build klasöründeki fixture'ın mutlak yolu relocated exe tarafından reddedilir.
M01 ürün kökü sözleşmesi korunur: main.dart'ın Platform.script parent'ı, exe'de
exe klasörü olur; fixtures kardeştir. Sadece exe'yi taşımak veri taşımaz.

Ürün yalnız kendi fixtures ağacını okur; test/derleyici ise kendi modülünün
`.dart_tool` dizininde paket, fixture ve benchmark dosyası **yazar**. Bu yazım
ürünün CLI yeteneği değildir. TemporaryDirectory parent'ı doğrulanır; yalnız
benzersiz test çocukları temizlenir. Kalıcı yerel ZIP saklanır. Python test
fixture'ları da yalnız fixtures/.dart_tool altındadır. OS ayarı değişmez.

## Benchmark protokolü ve yorum sınırı

Benchmark, belirli girdide süre/bellek ölçen kontrollü deneydir; hız yarışı değildir.
`benchmark.dart` ürün execute hattını aynı argümanlarla çalıştıran ayrı harness
(ölçüm düzeneği) executable'ıdır; ürün CLI çıktısını değiştirmez. AOT (ahead of
time, önceden makine koduna derleme) startup derlemesini çalıştırma zamanından ayırır.

- Aynı Türkçe/emoji satırından1000 ve 100000 fiziksel satır, aynı byte/hash kaydedilir.
  İki girdi de v1 limitlerindedir. Önce boyut başına1 ayrı ısınma süreci atılır;
  ardından3 yeni süreç ölçülür. Disk cache soğutulmaz; cold-disk iddiası yok.
- Stopwatch execute çağrısından hemen önce başlar, await tamamlanınca durur:
  dosya kontrolü+okuma+doğrulama+sayım+rapor inşası dahil, process startup ve ölçüm
  JSON'unun terminal yazımı hariçtir. StringBuffer'a ürün raporu yazımı dahildir.
- Python wall_us süreç başlatma+bekleme+stdout toplama dahil uçtan uca süredir;
  elapsed_us ile aynı sınırı ölçmez. Terminal/IDE yükü ve disk cache sonucu etkiler.
- ProcessInfo.maxRss byte cinsinden süreç ömrü resident-set high-watermark'tır:
  runtime, code, stack, buffers, GC ve paylaşılan sayfalar etkileyebilir. Saf Dart
  heap/algoritma belleği, allocated total, baseline çıkarılmış delta veya tüm
  sistem belleği değildir. Sonuç OS'ye bağlıdır; platformlar arası doğrudan kıyas yok.
- Ham 6 ölçüm, tekrar sırası, input/hash/byte/satır, runtime/OS/mimari ve kaynak/exe
  hash'leri BENCHMARK_RAW stdout satırındadır. Aynı veri cache release/measurements.json
  içine yazılır. Ölçüm değerleri makineye göre değişir; kendi koşumunun sonuçlarını kaydet. Medyan ve min/max peak aralığı raporlanır.
- Kalite kapısı doğru raporu, exit'i ve pozitif mevcut ölçümü ister; ms/RAM hız
  eşiği, belli oransal büyüme veya '100 kat satır=100 kat hız' varsayımı kullanmaz.
  İki boyutlu 6 örnek asimptotik bellek ispatı değildir; kaynakta bounded buffer ve
  sayaçlar, limit/diagnostic testleriyle birlikte yorumlanır.

Bu protokol farklı makinede de ham sonuç üretir; Windows x64 dışında paket kapısı
bilerek fail olur, başarı uydurulmaz. Burada yayın, code signing ve başka OS testi yok.

## Kaynaklar

Kaynaklara 2026-10-23 tarihinde erişildi. Belgelerin güncel
web sürümü kurulu SDK'nin en yeni olduğunu kanıtlamaz.
- [Platform.script](https://api.dart.dev/dart-io/Platform/script.html): compiled exe URI.
- [ProcessInfo.maxRss](https://api.dart.dev/dart-io/ProcessInfo/maxRss.html): süreç peak RSS,byte,OS farkı.
- [Stopwatch.elapsedMicroseconds](https://api.dart.dev/dart-core/Stopwatch/elapsedMicroseconds.html): elapsed tick dönüşümü.
- [dart compile](https://dart.dev/tools/dart-compile): exe ve runtime/yerel hedef.
