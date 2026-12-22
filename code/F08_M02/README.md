# F08_M02 — Ayrıştırıcı ve katman milestone'u

Temel: değişmeyen `code/F08_M01/LOGSCOPE_SOZLESMESI.md` v1. Bu dizin ayrı aşama görüntüsüdür; önceki modülün kaynağına import veya yazım yok.

Üretilen: gerçek argüman ayrıştırma, request veri nesnesi, kullanım/help akışı ve süreç adaptörü. Üretilmeyen: dosya okuma, JSONL analiz, yol güvenliği, rapor, maskeleme ve dağıtım. `main.dart` geçerli analiz isteğinde stdout boş, stderr `ANALYSIS_NOT_IMPLEMENTED`+LF, exit3 verir; bu **geçici geliştirme davranışıdır**, nihai v1 hata kodu veya dosya hatası değildir. Geçerli sözdizimi, geçerli/izinli yol demek değildir. M03 analiz sınırını doldurur; M05 yol politikası ekler. Bu aşamada gerçek veriye erişim yoktur.

## v1'i daraltmadan netleştirilen kararlar

- Help metni byte düzeyinde `Usage: logscope --input <path> [--level info|warning|error]\n       logscope --help\n`. Buradaki `\n` gösterimi LF byte'ıdır; gerçek çıktıda ters eğik çizgi/n karakterleri yoktur. Kullanım hatasında yalnız `USAGE\n`, stdout boş, exit2.
- Değer `--` ile başlıyorsa eksik/geçersiz değer: yeni seçenek değer olarak yutulmaz. `--input --level error` reddedilir. Tek `-` yolu da kullanım hatasıdır; stdin veya literal dash dosyası bu gramerde yoktur. `-draft.jsonl` sıradan path değeri olarak kabul edilir; sonra dosya politikası değerlendirilecektir.
- Yalnız sıfır uzunluklu değer boştur. İçinde boşluk olan yol (`çalışma verisi.jsonl`) tek argüman halinde korunur; `" "` da sözdizimsel değer, dosya geçerliliği iddiası değildir. Trim ederek dosya adını değiştirmiyoruz.
- `--input=a` seçenek biçimi yasaktır; `--input a=b` path değeri olarak geçer. `--help` yalnız tek argüman olarak geçer. Seçenek adları ve level değerleri case-sensitive. `--input`/`--level` tekrarı aynı değeri verse bile reddedilir. Varsayılan level null, “filtre yok” demektir.

## Katman sahipliği

`request.dart`: alan adlarıyla ifade edilmiş analiz isteği; IO yok. `parser.dart`: saf sözdizimi/izinli değer denetimi; IO yok. `application.dart`: önce parse, sonra help veya analyze; kullanım hatası dışında başka hatayı yutmaz. `main.dart`: stdio/OS exit adaptörü; analiz callback'i açıkça uygulanmamış sınırdır. Callback, fonksiyonu parametre olarak vermektir; framework/container gerekmez. Testte spy (çağrıyı sayan küçük gözlemci) aynı analiz sınırının çağrılma sayısını kontrol eder. Gerçek adaptör henüz dosya açmaz; gelecekte dosya açacak işin kullanım hatasında hiç çağrılmadığı kanıtlanır.

Süreç denetimi `check.py process`: shell kullanmadan argüman listesiyle gerçek Dart alt süreçleri başlatır; returncode/stdout/stderr byte'larını ayrı ve birebir karşılaştırır. Test klasörü yalnız bu milestone'un `.dart_tool` alanıdır. Unit denetimi saf parser, girdi korunumu ve IO-sınırı çağrı sayısını; risk denetimi bozuk argümanlar/ham tanı sızıntısını sınar. Tam LogScope güvenliği veya diğer işletim sistemleri kanıtı değildir.
