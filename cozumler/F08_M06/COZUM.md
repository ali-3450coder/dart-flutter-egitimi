# Ayrı çözüm ve faz kabul gerekçesi

Önce öğrenci kendi kanıtını üretir. Bu dosya üretim kapanışının öğrenci başarısı
olmadığını değiştirmez. main.dart küçük uygulamanın çözümüdür: üç kanalın birinde
fark bile regresyondur; || bu 'herhangi biri' kararını ifade eder. Her probe başına
tek add bulunduğundan iki yanlış kanal çift hata adı üretmez. Yeni sonuç listesi
girişe dokunmaz. Alternatif where+map aynı sonucu verir; açık döngü hata ayıklamayı
kolaylaştırır. Test sırayı,LF farkını,exit/stderr ayrı farkını ve boş girdiyi sınar.

## Faz kabul görevinin ayrı referans sonucu

Dersin7 satırlık dağılımı için örnek sentetik JSONL `acceptance.jsonl` içindedir.
Fiziksel satır3,6,7 bozuk; geçerliler1 info,2 warning,4 error,5 info. Filtre yokken
accepted4/rejected3/matched4/levels info2,warning1,error1; exit1. Tanılar tam olarak
INVALID_RECORD line=3, line=6, line=7 ve her birinin ardından LF'dir. warning
filtresinde accepted4/rejected3 aynı kalır; matched1/info0/warning1/error0.
Ürün message alanlarını basmadığı için sentetik email/token çıktıya girmez.

Öğrenci fixture'ı kendi relocated paketinin fixtures altına kopyalar; `--input
fixtures/acceptance.jsonl` ve aynı komuta `--level warning` ekleyerek doğrular.
Farklı cwd'de exe mutlak yolla çağrılır; girdi yine ürün köküne göredir. Dosyanın
son satırı LF olmadan da sayılır. Hata sayısı filtreyle azalmaz: doğrulama filtreden
öncedir. Aksi sonuçta yalnız bekleneni değiştirerek testi yeşile boyama.

Fatal deneyi: ayrı dosyaya önce geçerli JSONL+LF, ardından4097 x byte koy. LIMIT/3,
stdout boş beklenir.25 bozuk satır ayrı deneyinde rejected25 ve exit1, ilk20 satır
tanısı+DIAGNOSTICS_TRUNCATED vardır; kısmi rapor fatal rapordan ayrılır. Eksik dosya
IO/3; duplicate input USAGE/2. Üç kanal ayrı tutulur, stderr'i stdout'a birleştirip
birleşik metin testi yapmak ürün sözleşmesini eksik sınar.

Teslimde ZIP+hash listesi, fixtures, raw6 ölçüm ve sınır/gerekçe belgesi bulunmalı.
Süre/peak RSS değerleri makineye bağlıdır; bu dosya öğrenciye kopyalanacak sayılar
vermez. Ölçümü kendi makinende `release_check.py` ile üret.
Bağımsız teslimin kendi ölçümleri ve kendi dosya hash'leri gerekir. 'Hızlı' veya
'O(1) kanıtlandı' demek için bu6 örnek yeterli değildir. TOCTOU ve lisans/yayın
sınırları dürüstçe korunur. Kabul kontrol listesi öğretmenin değerlendirmesidir;
öğrenci kanıtı olmadan ogrenci/ILERLEME değişmez.

Ayrı referans fixture'ın kanalı `python -X utf8 cozumler/F08_M06/acceptance_check.py`
ile gerçek source sürecinde doğrulanır. Bu araç yalnız benzersiz fixtures/.dart_tool
çocuğuna kopya yazar; çözüm fixture'ı veya kapalı milestone değişmez.
