# F08_M03 — Streaming temiz olay analizi milestone'u

Temel v1: `code/F08_M01/LOGSCOPE_SOZLESMESI.md`; gramer netleştirmesi `code/F08_M02/README.md`. Bu milestone kendi request/parser kopyasını kullanır; kapanmış modülden import/yazım yok. ANALYSIS_NOT_IMPLEMENTED yerine temiz kaynakta gerçek R01/R05 sayımı+JSON raporu çalışır.

## Açık kapsam farkları

- İlk bozuk JSON/schema/boş satır/bareCR'de durur: stdout boş, stderr `INVALID_RECORD line=N`+LF, exit3. **Bu geçici fail-closed geliştirme davranışıdır; nihai R02 kısmi başarı/exit1 uygulanmadı.** M04 yeni milestone'da continue/rejected/bounded tanı ve hata sahipliğini tamamlar. Buradaki rejected0 yalnız tamamen temiz okuma sonucu raporudur.
- BareCR (13'ü hemen10 izlememesi veya EOF) INVALID_RECORD; CRLF iki chunk'a bölünebilir. Yalnız LF/CRLF ayırır; LineSplitter'ın bareCR'yi de ayırması bilinçli kullanılmaz. Satır sonlandırıcısı payload limitine dahil değil, dosya byte limitine dahildir.
- Prefix BOM her fiziksel satırda ENCODING; utf8.decode bunu sessiz atabildiğinden byte denetimi önce gelir. Message string'inin içindeki U+FEFF, yasak kontrol/surrogate olmadığı için diğer geçerli scalar gibi kabul edilir. Eşsiz surrogate JSON escape üzerinden gelebilir ve açık aralık kontrolüyle reddedilir.
- Kaynak limitleri v1 aynıdır:4096payload byte,10485760toplam byte,100000fiziksel satır. Decoder'dan önce bounded framer korur. Ayarlanabilir named limitler yalnız framer birim deneyleri içindir; CLI daha büyük limit seçeneği sunmaz. Buffer en fazla4096int öğedir; gelen chunk, decode/JSON nesnesi ve VM maliyeti ayrıca vardır. Bu ölçülmüş RSS veya kesin toplam RAM iddiası değildir.
- Gerçek CLI File.openRead kullanır, dosyayı bütün olarak readAsString/readAsLines/toList yapmaz. **Fixture kökü/link güvenliği henüz yoktur. Yalnız bu milestone'un sentetik fixture'larıyla çalıştır; gerçek log veya özel dosya verme.** M05 v1 path sınırını uygulayacaktır; mevcut parser path'i güvenli saymaz. Dosya açma/okuma hatası IO/exit3; diğer beklenmeyen iç hata politikası M04'te tamamlanacak.
- Rapor sırası accepted,rejected,matched,levels ve info,warning,error; çıktı yalnız EOF sonrası. Saat/path/message raporda yoktur. M04 deterministik/partial tüm hata birleşimlerini derinleştirir; burada temiz filtre çıktısı gerçek byte karşılaştırmasıyla doğrulanır.

## Akış ve kaynak sahipliği

File.openRead→frameLines→parseEvent/readEvents→analyzeEvents→JSON stdout. Chunk satır değildir: ç karakterinin byte'ları ve CR/LF farklı chunk'ta olabilir. LF byte'ı UTF8 çokbyte devam byte'ı olamaz; sınırlı bir fiziksel satırı tamamlayıp strict decode etmek bu nedenle güvenlidir. async* await for zinciri bütün kayıtları listeye toplamaz. Tüketici hata/kesilme durumunda upstream aboneliği bırakmalıdır; File.openRead kaynağı tamamlanınca veya abonelik iptal edilince kaynaklar serbestlenir. İlgili kontrol testte kaynak finally gözlemiyle değerlendirilir, OS dosya tanıtıcısı sayısı ölçüldü denmez.

## Kanıt

check.dart: chunk boyları1/2/3/7/4096; schema/tür/Unicode; ilk kusurda fail-closed ve async usage sınırı. risk.dart: gerçek4095/4096/4097 byte,10MiB±1 dosya ve100000±1 satır sınırları. check.py mutation gerçek limit guard'ını bozup aynı testin özgül kusuru reddettiğini gösterir; process gerçek CLI stdout/stderr/exit karşılaştırır. Test dosyaları ve geçiciler yalnız `.dart_tool` altında; ürün örnek fixture'ları sabittir. Öğrenci ayrı kopyada kendi dar schema/stream/filter işini uygular.
