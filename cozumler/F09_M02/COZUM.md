# F09_M02 — Ayrı gerekçe

Küçük uygulamada tek eksik, flutter altındaki assets listesine
assets/data/message.txt kaydıdır. Dosya ve kullanım zaten doğrudur. Hazır çözüm
bu kaydı ekler; testi devre dışı bırakmaz. Alternatif assets/data/ dizin kaydı
doğrudan çocukları paketler; bu kadar küçük örnekte tek dosya daha açık sınırdır.

Bağımsız taşıma görevinde assets/notices/welcome.txt disk yolu, YAML listesi ve
messageAsset sabiti aynı yeni değeri almalıdır. Dosya içeriği aynı kalır; test
beklenen metni değiştirilmez. Eski kullanım anahtarı kaynak artık paketlenmediği
için reddedilir. Yeni font kopyalamaya gerek yoktur; LessonRoboto bildirimi,
Roboto-Regular.ttf ve lisansı korunur. Gerçek öğrenci kopyasını değiştirmek
öğrenciye aittir; burada çözüm kaynakları sabit kalır.

Paket adı package: URI'sinin parçasıdır; klasörü taşımak paket adını otomatik
değiştirmez. Lockfile çözülmüş sürümleri korur; keyfî silme çözümün kaymasına
neden olabilir. Flutter testi asset byte'larını doğrular, ekranda font seçimi,
Android izinleri veya tarayıcı etkileşimini doğrulamaz.
