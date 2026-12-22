# F08_M05 — Fixture sınırı ve dar maskeleme milestone'u

Sabit v1 `code/F08_M01/LOGSCOPE_SOZLESMESI.md`; M02 gramer, M04 partial/diagnostic/rapor değişmezleri bu milestone'un bağımsız kaynak kopyasında korunur. Eski milestone'a import/yazım yok.

## Ürün kökü ve yol politikası

Bu milestone'un ürün proje kökü code/F08_M05 dizinidir. Main bunu Platform.script konumundan türetir; izinli kök ürünün fixtures altıdır. Relative input ürün köküne göre çözülür: `--input fixtures/clean.jsonl`. proje çalışma dizininden `code/F08_M05/fixtures/clean.jsonl` relative input verme; bu ürün köküne ikinci kez eklenir ve IO olur. Mutlak input aynı kök denetimine tabidir. Cwd değişimi izinli kökü değiştirmez.

Uri.file girdiyi dosya yolu olarak kodlar; URI.parse ile query/scheme yorumu yapılmaz. URI çözümü . ve .. segmentlerini normalize eder. Fixture kökü bileşen bazında karşılaştırılır; fixtures_evil gibi string-prefix kardeşi kabul edilmez. Kökün kendisi, dizin, eksik/erişilemeyen dosya ve dış kaçış IO/3, stdout boş. Bileşen karşılaştırması tam yazımladır: Windows case/8.3 alias kabulü vaat edilmez; dosyanın ürün köküyle aynı yol yazımını kullan. Windows drive-relative/root-relative/UNC/device namespace, ADS ':' son eki, reserved DOS device adları ve nokta/boşluk sonlu alias bileşenleri bilinçli kapsam dışıdır, IO üretir. . ve .. normalizasyon işaretleri bundan ayrıdır.

Sadece son dosyayı typeSync(followLinks:false) ile kontrol etmek yeterli değildir: üst dizin link olabilir. ProjectRoot dahil volume kökünden dosyaya tüm normalized gerçek bileşenler directory/file beklenerek denetlenir; link hedefi içeride olsa bile link reddedilir. Ek raw input segment yürüyüşü link/.. ile normalizasyonda kaybolan linki de reddeder. Kontrollerden sonra yalnız normalize edilmiş File açılır. typeSync hata/notFound sonucunu da reddeder. resolveSymbolicLinks kullanarak hedefi içeri sokmak link reddinin yerine geçmez.

TOCTOU (kontrol/kullanım arası yarış) bitmedi: typeSync ile openRead arasında başka süreç dosyayı değiştirebilir. Deney varsayımı fixture ağacının çalışma sırasında değiştirilmemesidir. Bu standart API akışı düşmanca yerel süreçlere karşı OS sandbox veya atomik no-follow open garantisi değildir. Hardlink kimliği/izin yönetimi, ağ erişimi ve gerçek log keşfi kapsam dışı; ürün fixture okumakla sınırlıdır.

## Hassas veri politikası

Aggregate JSON message içermez; stderr yalnız sabit kod/satır numarası içerir. Bu politika maskelemeden daha dar çıktı yüzeyi sağlar ve M04'teki gibi sürer. masking.dart ayrı eğitim yardımcı işlevidir; CLI'ye bağlanmaz, yeni argüman/rapor alanı eklemez. Girdi şeması tam label/email/token opsiyonel String alanlarıdır; bilinmeyen alan ret. label korunur, email/token tümüyle [REDACTED] olur; boş değer de aynı sabit maskeyi alır. Yeni Map döner, girdi değişmez. Label içine yazılmış sır keşfedilmez; evrensel kişisel-veri detektörü, şifreleme veya anonimleştirme iddiası yok.

## Kanıt matrisi

path_check ordinary: relative/absolute/cwd/normalize, kaçış/kardeş/dizin/eksik/Windows alias ret. path_check links: gerçek Link.createSync ile leaf, nested link/.., broken, dış hedef, fixture kökü ve ürün atası link reddi. Oluşturma yetkisi yoksa test başarısızdır; skip/N/A veya lexical testle yerine koyma yok. Windows resmî Link API Administrator veya Developer Mode ister; ayar otomatik değiştirilmez.

process_check.py: 25 gerçek süreçte cwd/rapor gizliliği, byte4095/4096/4097,10MiB±1,100000satır±1,encoding sonrası fatal,usage önceliği ve Windows CreateFileW share=0 ile gerçek sharing-denied IO. Handle finally kapanır; sonra aynı dosya başarıyla okunur. Bu test Windows içindir, diğer OS erişim kanıtı değildir. check.dart partial/filter/error ownership; diagnostic_check.dart 1000 bozuk ardından IO ve bounded tanı; masking_check.dart boş/Unicode/unknown/input korunumu/scope sınırı.

Dart test temp'leri yalnız modül .dart_tool altında benzersizdir; finally önce resolved hedefin aynı parent'ın doğrudan çocuğu olduğunu doğrular, sonra o dizini siler. Recursive delete link hedeflerini izlemez. Python süreç fixture'ları yalnız fixtures/.dart_tool benzersiz TemporaryDirectory altındadır; parent doğrulanır ve cleanup yapılır. Global izin/ACL/PATH/registry değişikliği yoktur.
