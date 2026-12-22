# Benchmark ve yerel teslim

İlk öğretim: [[F08_M06]]. · İlgili: [[SBOM_ve_Lisans_Kaniti]] (yerel teslimin lisans/bağımlılık bildirimi bu notun SBOM disiplinine karşılık gelir)

Benchmark belirli veri/ortam/ölçüm aralığındaki gerçek
süre ve bellek gözlemidir. Stopwatch execute aralığı ile uçtan uca process wall
süresi farklıdır. ProcessInfo.maxRss süreç ömrü resident-set tepesidir; saf Dart
heap veya algoritma belleği değildir. Yeni süreç, aynı byte/hash,ısınma,tekrar ve
ham veri ölçümü yorumlanabilir yapar; sabit hız eşiği fonksiyonel oracle değildir.

Yerel release executable+fixtures+kurulum+lisans/bağımlılık bildirimi+hash listesidir.
SHA256 byte değişimini gösterir; imza değildir. Paket yeni klasör/cwd'de test edilir.
Platform.script compiled exe URI'sini verir; ürün kökü exe parent'ıdır. Fixture
kardeş kalır. Kaynak çalışmasının başarısı taşınmış exe kabulünü tek başına kanıtlamaz.

Örnek/protokol ve gerçek ham snapshot code/F08_M06 içindedir. TOCTOU sınırı ve
platform kapsamı teslimin parçasıdır. Üretim kapanışı öğrencinin bağımsız teslimi
tamamladığı anlamına gelmez.
