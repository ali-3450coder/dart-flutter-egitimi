# F08_M02 — Sabit öğrenci başlangıcı

[[CALISMA_DUZENI]] uyarınca `exercises/F08_M02` klasörünün tamamını dosya gezgininde `ogrenci/calisma/F08_M02` konumuna kopyala; mevcut çalışmanın üzerine yazma. Yalnız `ogrenci/calisma/F08_M02` içinde düzenle. Bu dizindeki dosyaları değiştirme.

## Küçük uygulama

Öğrenci kopyasında `NOTLAR.md` oluştur. LogScope parser'ının `--input a --input b` isteğini neden reddettiğini ve map'e son değeri yazmanın hangi gereksinimi ihlal ettiğini açıkla. Ardından `--level warning --input "çalışma verisi.jsonl"` için request alanlarını, null level farkını ve analyze sınırının çağrı sayısını yaz. Kaynak çözümünü kopyalama; M02 çalışan test çıktısıyla kendi açıklamanı karşılaştır.

## Bağımsız ödev — Echo-plan

`echo.dart` içindeki parseEcho'yu uygula; main.dart verilmiş uygulama/süreç sınırıdır. Gramer:

- `echo-plan --word <text> [--repeat 1|2|3]`; word zorunlu ve boş değil. İçinde LF/CR yasak; değer `--` ile başlayamaz. Tek `-` burada sıradan metindir (LogScope path kuralı değildir).
- repeat yoksa1, varsa yalnız tam `1`, `2`, `3`; `01`, `+1`, `0`, `4` yasak. `int.parse` yalnız bu üç metni doğruladıktan sonra kullanılabilir; parse sayıyı int'e çevirir.
- Sıra bağımsız; her seçenek en fazla bir kez. Bilinmeyen, kısa, eşittirli seçenek ve pozisyonel argüman, eksik değer, tekrar, help ile birleşim kullanım hatasıdır. Yalnız `--help` null döndürür; öteki hatalarda `throw const EchoUsageError()`.
- `contains('\n')` veya `contains('\r')`, string içinde LF/CR bulunup bulunmadığını bool olarak verir; bunlar yeni güvenlik kuralının basit parça aramasıdır. Girdiyi trim ederek veya listeden eleman silerek değiştirme.
- Başarılı parser `EchoRequest(word:..., repeat:...)` verir. main her tekrarı tek LF ile stdout'a yazar, stderr boş/exit0; kullanım hatası stdout boş, stderr `USAGE`+LF/exit2; help sabit echoUsage/exit0. Hatalı/help girdide perform callback'i çağrılmamalı.

Kopya içinde `dart check.dart` çalıştır: başlangıç **RED ve exit1** verir. Bu bilinçli eksikliktir; mevcut null her isteği help sanır. Tamamlandığında GREEN/exit0 beklenir. Sonra `dart main.dart --word çalışma --repeat 2`: iki ayrı `çalışma` satırı/exit0; `--repeat 01` ile stdout boş/USAGE/exit2. PowerShell'de hemen ardından `$LASTEXITCODE` değerine bak.

Teslim: parser, kendi en az2 yeni negatif örneğin (örneğin --repeat eksik ve sonradan eklenen extra), gerçek süreç çıktıları ve NOTLAR.md katman gerekçesi. Analyze/format komutlarını öğrenci kopyasında çalıştır. Testi beklenen metni değiştirerek yeşile boyama. Ayrı çözümü kendi denemenden sonra aç.
