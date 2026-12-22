# F08_M04 — Kısmi başarı ve hata sahipliği milestone'u

Sabit temel `code/F08_M01/LOGSCOPE_SOZLESMESI.md`; M02 README grameri değişmez. M03 kaynakları bu dizine bağımsız kopyalanmıştır; kapalı milestone import edilmez/değiştirilmez.

R02: bozuk JSON/schema/boş satır/bareCR kaydı rejected sayılır ve sonraki LF kaydına geçilir. CRLF kabul; bareCR yeni ayırıcı değildir, içinde bulunduğu fiziksel LF kaydı bozuktur. EOF'taki bareCR de bir bozuk kayıt. Katı UTF8/BOM/limit ve kaynak hatası dosya fatalidir. İlk20 INVALID_RECORD tanısı,21.bozukta bir DIAGNOSTICS_TRUNCATED, sonra yalnız sayaç. Tanı limiti toplam bozuk kayıt sayısını sınırlamaz.

R03: runner.execute parse/help akışını kullanır; kullanım hatasında open hiç çağrılmaz. Open senkron hatası ve stream asenkron hatası aynı analyze try'ındadır. InputFailure ENCODING/LIMIT, FileSystemException IO, beklenmeyen iç hata INTERNAL/exit3. EOF'a ulaşmadan stdout yazılmaz; önceki sınırlı tanılar stderr'de kalabilir. Terminal yazma/süreç öldürülmesi sözleşmenin kontrol dışı sınırıdır.

R06: aynı input/filtre için sabit anahtar sırası, tamsayı sayaç ve tek LF; tarih/path/message yok. accepted filtre öncesi, matched/levels filtre sonrası. stdout JSON sonunda0/1; usage2; fatal3. Sayısal max algoritması kullanılmaz.

M05 kök/link politikasını ve ayrı maskeleme becerisini uygular. Bu milestone'da yol kısıtlaması henüz yok; yalnız sentetik fixture/test dosyaları kullan. Kaynak limitleri M03'ten korunmuştur, kapsamlı sınır tekrarları eski kanıtı değiştirmez. Benchmark/paketleme/diğer OS kanıtı M06 ve sonraki fazlardır.

check.dart enjekte stream'le error ownership/cleanup/19-20-21-25 tanı/chunk/filtre/usage sınar. check.py shell kullanmadan10gerçek CLI sürecinde stdout/stderr/exit byte karşılaştırır; aynı partial dosyayı iki kez koşar. Temp dosyası yalnız bu dizinin .dart_tool alanındadır. Ürün kaynaklarında bütün dosyayı toList/readAsString ile toplama yoktur.

Risk denetimi risk.dart: 1000 bozuk kayıt ardından IO ile 22 satırlık toplam tanı, boş stdout ve finally; ayrıca senkron open IO/INTERNAL.
