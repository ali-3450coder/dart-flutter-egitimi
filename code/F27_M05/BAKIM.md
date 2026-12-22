# Yerel yerinde bakım

`verify_release.py`, kurulu Dart ve Python ile sentetik salt okunur örneği analiz eder, biçimini denetler ve testini çalıştırır. Ardından kaynak ZIP'i geçici konuma yazar ve bağımsız bir dizine açar. Paketten uygulamayı çalıştırmak için Dart SDK gerekir. Dosya listesi ve SHA-256 değerleri manifestte bulunur. SHA-256 doğrulaması güvenilir hash kaynağı gerektirir. Bu deney imzalama yapmaz.

BILESENLER.json, bu dersin makinece okunabilir bileşen envanteridir. Bir üretim SBOM'u yayınlanan gerçek ürüne ait bileşenleri, sürümleri ve ilişkileri lisans bilgileriyle temsil etmelidir. Bu küçük özel biçim SPDX ya da CycloneDX uyumluluğu iddia etmez. Dart SDK ürün ZIP'ine alınmaz. `NOASSERTION` lisansın bu kayıtla tayin edilmediğini belirtir, dağıtım izni vermez. İlgili hak sahibi ve paket lisansları doğrulanmadan yayınlanmaz.

CI akışına aynı sırayla analyze, format denetimi, test ve paket smoke koşumu eklenir. Burada aynı komutlar gerçekten yerelde çalıştırılır. Uzak CI, ağdan yayın ve imzalı release bu teslimin kapsamı dışındadır. Sürüm değişiminde envanteri, risk kaydını, test çıktısını ve geri dönülebilir önceki paketi birlikte güncelle.
