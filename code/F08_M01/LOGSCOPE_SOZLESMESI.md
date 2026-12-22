# LogScope P1 — Sözleşme v1 / F08_M01 milestone

Bu dosya karar ve kabul hedefidir; tam ürünün çalıştığına dair kanıt değildir. F08_M02–M06 uygulaması bu sabit belgeyi referans alır. Uyumsuz ihtiyaçta eski milestone'u değiştirmek yerine sonraki modülde gerekçeli sürüm/karar farkı yazılır. kaynak bu modülün kanıt kümesinde korunur.

## Kullanıcı amacı ve kapsam

Öğrencinin eğitim projesinde yerel **sentetik fixture** olaylarından tekrarlanabilir özet üretmek. Fixture, test için hazırlanmış deneme verisidir; gerçek sistemden toplama izni değildir. Ağ, shell komutu, gerçek log keşfi, recursive dizin gezme, kayıt dosyası yazma yok. P1 yalnız aşağıdaki alanlar ve filtreyle sınırlı. Hız hedefi bu modülde ölçülmedi; F08_M06 ölçüm protokolü ve ham kanıt teslim eder.

## CLI v1

Hedef çağrı: `logscope --input <path> [--level info|warning|error]`. Paketleme öncesi eşdeğeri `dart run bin/logscope.dart` ardından aynı argümanlardır; bu milestone'da böyle bir dosya yok.

`--help` tek başına stdout'a tam kullanım metni ve LF verir, exit0; başka argümanla birleşirse kullanım hatası. Seçenekler sıra bağımsız, her biri en çok bir kez; `--input` zorunlu, boş değer yasak; `--level` yoksa tüm seviyeler. Büyük/küçük harf duyarlı. Bilinmeyen seçenek, pozisyonel argüman, eksik değer, yinelenme veya izin verilmeyen seviye exit2. `--x=y`, kısa seçenek, stdin ve `-` özel yolu desteklenmez. Boşluk içeren yolu terminal tek argüman olarak iletmelidir; program shell ayrıştırmaz. Kullanım doğrulaması dosya açılmadan biter.

## Güven sınırı ve girdi

Kullanıcı argümanı → yol denetimi → dosya byte'ları → UTF-8/JSON doğrulama → alan doğrulama → sayım → rapor. Her ok, güvenilmeyen temsilin bir sonraki bileşene geçtiği sınırdır. JSON ayrıştırılmış olmak alanların geçerli olduğu anlamına gelmez.

Dosya kökü ürün proje kökünün `fixtures` dizinidir; çalışma dizinine göre farklı anlam yüklenmez. İzinli dosya bu kökün içinde olmalı; kök ve tüm yol bileşenlerindeki sembolik bağlantılar reddedilir. Mutlak/göreli yol aynı sınıra tabi; `..` normalleştirme sonrasında dışarı çıkamaz. Dizin, eksik yol veya erişilemeyen dosya exit3. Yol kontrolü ile açma arasında dosya değişebilir (TOCTOU: kontrol/kullanım arası yarış); standart dosya API'siyle düşmanca yerel süreçlere karşı mutlak sandbox garantisi yoktur. Deney koşulu: fixture ağacı çalışma süresince başka süreç tarafından değiştirilmez. F08_M05 bu sınırı uygular ve sınırlar; gerçek log erişimi yetkilendirilmiş sayılmaz.

## JSONL v1 ve schema

JSONL, her fiziksel satırda tek JSON değeri taşıyan metin biçimidir. Bu projede her satır JSON **object** olmalı. UTF-8 geçerli olmalı, BOM yasak. LF ve CRLF satır sonları kabul; son satırın sonlandırıcısı isteğe bağlı. Boş dosya geçerli; boş/yalnız boşluklu satır bozuk kayıttır. JSON string içindeki kaçışlı `\n` fiziksel satır ayırmaz. Sonlandırıcı dışındaki satır en çok4096 byte; tüm dosya en çok10485760 byte; en çok100000 fiziksel satır. Bu eşikler ürün kararıdır, Dart garantisi değildir. Limit aşımı veya geçersiz UTF-8 dosya düzeyinde ölümcül hatadır; sınırsız satırı bellekte biriktirmeden denetlenmelidir.

Alan kümesi tam olarak `level`, `message`:

- `level`: JSON string; yalnız `info`, `warning`, `error`.
- `message`: JSON string; 1..256 Unicode scalar value (Dart `runes.length`) uzunluğu. Geçersiz eşsiz surrogate reddedilir. U+0000..U+001F ve U+007F kontrol karakterleri yasak; diğer Unicode içerik, Türkçe dahil, korunur. E-posta/anahtar gibi içerik sentetik olabilir ama raporda asla yansıtılmaz.
- Eksik/fazla alan, yanlış tür, null, array/number kök, bozuk JSON bozuk kayıttır. Yinelenen object anahtarı bu v1'de JSON çözücünün son değer davranışıyla değerlendirilir; tekrarın kendisi ayrı ret sebebi değildir. Böylece standart çözücüyle iddia edilmeyen bir duplicate detektörü varmış gibi davranılmaz.

Örnek geçerli satır: `{"level":"info","message":"çalışma başladı"}`. Bozuk örnek: `{"level":"INFO","message":"x"}`. Bir bozuk kayıt diğer satırların işlenmesini durdurmaz; ham içerik terminale basılmaz.

## Gereksinim ve kabul matrisi

| Kimlik | Tetikleyici → gözlenebilir sonuç | Kabul örneği / beklenen |
|---|---|---|
| R01 | EOF'a kadar dosya okunmuş ve bozuk kayıt yok → tam rapor, exit0 | 2 geçerli info → accepted2,rejected0,matched2,info2 |
| R02 | EOF'a kadar okunmuş, en az1 bozuk kayıt var → tam rapor, stderr tanıları, exit1 | info+bozuk+error → accepted2,rejected1,matched2,info1,error1 |
| R03 | Okuma/UTF-8/yol/limit hatası → stdout boş, stderr sabit kod, exit3 | geçerli satırdan sonra okuma hatası → önceki sayaçlar raporlanmaz |
| R04 | Kullanım hatası → dosyaya dokunmadan stdout boş, stderr kullanım kodu, exit2 | iki `--input` → USAGE |
| R05 | Geçerli kayıtlar filtrelenir, accepted filtre öncesidir → matched ve levels filtre sonrası | info+error, `--level error` → accepted2,rejected0,matched1,info0,error1 |
| R06 | Aynı byte/argüman → aynı rapor byte'ları | iki tekrar eşit; saat/yol/rasgele kimlik raporda yok |
| R07 | Ham girdi güvenilmiyor → stdout yalnız sayılar/sabit anahtarlar; stderr yalnız sabit kod+satır | mesajda sahte terminal metni/e-posta → hiçbir ham mesaj/yol çıktıda yok |
| R08 | Kaynak sınırı aşılır → R03 ve sınırlı bellek/diagnostic | 4097 byte satır veya100001.satır veya10485761.byte → LIMIT |

## Rapor ve hata sözleşmesi

Başarılı veya kısmi okumada stdout tek compact JSON object ve **tek LF**. Anahtar sırası tam: `accepted`, `rejected`, `matched`, `levels`; levels sırası `info`,`warning`,`error`. Örnek: `{"accepted":2,"rejected":1,"matched":2,"levels":{"info":1,"warning":0,"error":1}}`. Sayılar nonnegative int, accepted+rejected fiziksel satır sayısı; matched<=accepted ve levels toplamı=matched. Boş dosya bütün sayaçlar0, exit0. Tamamı bozuk dosya accepted0/rejectedN, exit1. Filtre hiç eşleşmezse matched0 ama accepted değişmez. Sıralama dosya giriş sırasındadır; raporda olay listesi tutulmaz.

stderr tanıları: bozuk kayıt için `INVALID_RECORD line=N` (1 tabanlı); en fazla ilk20 bozuk satır için satır tanısı, sonra bir kez `DIAGNOSTICS_TRUNCATED`; devamında sayaç tutulur. Dosya hatası tek `IO`, `ENCODING` veya `LIMIT`; kullanım `USAGE`. Her tanı tek LF ile biter; stack trace, ham OS mesajı, dosya yolu, ham satır ve message yasak. Fatal hata öncesinde yazılmış sınırlı INVALID_RECORD tanıları kalabilir; son satır fatal kodudur. stdout bütün okuma başarıyla tamamlanana kadar yazılmaz; bu nedenle fatal kısmi özetle karışmaz. Beklenmeyen iç hata exit3 ve `INTERNAL`; geliştirici hata nedeni testte incelenir, kullanıcı verisi terminale saçılmaz.

Sonuç önceliği: kullanım önce doğrulanır (2); sonra dosya düzeyinde ölümcül hata (3); tamamlanmış okumada bozuk kayıt (1); temiz okuma (0). Sayısal büyüklük öncelik algoritması değildir. İşletim sistemi tarafından öldürülme/terminal yazma hatasında normal rapor/exit garantisi verilemez; kontrollü hata sözleşmesi ayrı, süreç dışı arıza ayrı değerlendirilir.

## Tehdit modeli

Tehdit modeli: korunan varlık, saldırganın kontrolü, güven sınırı, olası zarar ve uygulanacak kontrolün birlikte yazılmasıdır. Burada saldırgan argüman ve fixture içeriğini seçebilir; host'u ele geçirmiş olduğu varsayılmaz.

| Tehdit | Varlık/sınır | Kontrol ve negatif kabul | Bağ |
|---|---|---|---|
| T01 yol kaçışı | yerel özel dosyalar / argüman→dosya | kök+link reddi; `../secret` ve dış link exit3/IO | R03,R07 |
| T02 sınırsız satır/tanı | RAM ve terminal / byte→kayıt | byte/satır/dosya limitleri, ilk20 tanı;21 bozuk satırda21.satır ham tanısı yok | R08,R02 |
| T03 log/terminal enjeksiyonu, sır sızıntısı | çıktı tüketicisi/gizlilik / kayıt→çıktı | kontrol karakterli message ret; tüm message'lar özetten çıkarılır; ham yol/satır yok | R07 |
| T04 sessiz veri kaybı | raporun doğruluğu / doğrulama→sayım | rejected sayısı ve exit1;2 geçerli+1 bozuk temiz görünemez | R02 |
| T05 yanlış tamlık iddiası | rapor güveni / okuma→stdout | fatalde stdout boş; ilk satırdan sonraki okuma hatası tam rapor vermez | R03 |

## Gerekçeli kararlar ve milestone haritası

ADR, mimari karar kaydıdır: seçenek, seçilen yol ve bedelini saklar. ADR01: bozuk kayıtta tüm dosyayı iptal etmek yerine sayıp devam; eğitimde kısmi kalite görünür, tüketici exit1'i ele almalıdır. ADR02: mesajları maskeleyip olay listesi basmak yerine yalnız aggregate (toplu sayım) rapor; sızıntı yüzeyi küçülür, tekil olay inceleme P1 kapsamından çıkar. F08_M05 ayrı dar maskeleme yardımcı fonksiyonu, öğrenci görevi ve pozitif/negatif testleriyle hassas veri maskeleme becerisini öğretir; ayrıca fixture/diagnostic çıktı politikasını doğrular. P1 raporuna message alanı veya yeni CLI yolu eklemez. Link oluşturma host yetkisine takılırsa hedef gevşetilmez; güvenli alternatif gerçek kanıt veya blocked kaydı gerekir. ADR03: sabit eşik ve sınırlı tanı; keyfi büyüklükte dosya desteklenmez ama kaynak davranışı sınanabilir.

M01: bu belge+yalnız outcome modeli. M02: gerçek argüman ayrıştırıcı/katmanlar ve R04. M03: streaming JSONL/alan doğrulama ve R01,R05. M04: R02/R03 hata sahipliği, deterministik rapor ve R06. M05: yol/limit/gizlilik, R07/R08. M06: bütünleşik kabul, benchmark, dağıtım. Bu eşleme uygulama kanıtı yerine geçmez; son faz denetimi her gereksinimin gerçek testini arar.
