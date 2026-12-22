# LogScope P1 yerel kurulum ve kullanım — Windows x64

Bu imzasız eğitim paketi yalnız sentetik fixture kullanır, internete çıkmaz.
Windows x64 üzerinde gerçek yerel AOT derleme ve taşınmış paket testi yapılır;
başka OS/CPU, temiz fiziksel PC, antivirus/SmartScreen kabulü doğrulanmış sayılmaz.
İmza, installer, PATH kaydı veya yönetici kurulumu yoktur.

1. proje kökünde `python -X utf8 code/F08_M06/release_check.py` çalıştır.
   Bu geliştirici adımı kurulu Dart SDK ve Python ister. Ağ/pub indirmesi yok.
2. `code/F08_M06/.dart_tool/release/logscope-windows-x64.zip` dosyasını yeni,
   boş ve link olmayan bir klasöre aç. logscope.exe ile fixtures kardeş kalmalı.
   SHA256.json dosya bütünlüğü listesidir; güvenilir yayıncı imzası değildir.
3. PowerShell ile açtığın klasöre geç ve `.\logscope.exe --help` çalıştır.
4. `.\logscope.exe --input fixtures/clean.jsonl` çalıştır: stdout compact JSON,
   accepted=2/rejected=0/matched=2/info=1/warning=0/error=1 ve exit0 beklenir.
   `$LASTEXITCODE` son programın durumudur. Başka komutu araya sokmadan kontrol et.
5. `.\logscope.exe --input fixtures/partial.jsonl` için accepted2/rejected1,
   matched2/info1/error1; stderr `INVALID_RECORD line=2`, exit1 beklenir.
   `--level error` eklenirse accepted2 kalır, matched1/info0/error1 olur.
6. Başka cwd'den `& 'C:\paket yolu\logscope.exe' --input fixtures/clean.jsonl`
   çağrısı aynı ürün kökünü kullanır. Örnek mutlak exe yolunu kendi yoluna uyarla.
   Input relative ise exe'nin klasörüne göredir; cwd'nin fixtures'i kullanılmaz.

Tüketici Dart SDK/Python kurmadan exe çalıştırır. SDK kurulu olmayan ayrı bir makinede
denemek, bağımlılık olmadığını gösteren en güçlü testtir. Yalnız exe'yi
taşırsan yanındaki fixtures kaybolur ve IO/3 alırsın. Tüm klasörü birlikte taşı.

Exit:0 temiz/help;1 tamamlanmış kısmi veri;2 kullanım;3 IO/ENCODING/LIMIT/INTERNAL.
Fatalde stdout boştur. Ham mesaj/yol raporlanmaz. `--help` başka seçenekle birleşmez.
Kökün dışı, eksik dosya/dizin ve sembolik link reddedilir. Eşikler4096 byte/satır,
10 MiB/dosya,100000 satır; en fazla20 satır tanısı ve bir truncation tanısı.

Güvenlik sınırı: fixtures ağacı okuma sırasında başka süreç tarafından değişmez.
Standart yol kontrolü+openRead TOCTOU yarışını atomik çözmez. Hardlink/ACL,
düşmanca yerel süreç, gerçek log keşfi ve OS sandbox garantisi kapsam dışıdır.
Gerçek logları buraya kopyalama; yalnız yetkili sentetik veri kullan.

Kaldırma: paketi kapatıp yalnız çıkardığın klasörü sil; sistem ayarı kurulmadı.
Uygulama lisansı için LICENSE.txt, SDK bildirimi için
DART_LICENSE.txt ve bakım için DEPENDENCIES.md oku.
