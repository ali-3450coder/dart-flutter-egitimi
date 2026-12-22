# Gereksinim ve tehdit modeli

İlk öğretim: [[F08_M01]]. · İlgili: [[Tehdit_Modeli_ve_Guven_Siniri]] (varlık→güven sınırı→zarar zinciri burada ilk kurulur, F21'de aynı çatıyla derinleştirilir)

Gereksinim, belirli tetikleyici altında gözlenebilir davranış ve sınırdır. Kabul örneği bağımsız beklenen sonuçla bu davranışı sınar; “güvenli/hızlı” tek başına gereksinim değildir.

Tehdit modeli varlık→güvenilmeyen girdi→güven sınırı→zarar→kontrol→negatif kabul zinciridir. Kontrolün kodu henüz yoksa belge tasarım hedefidir, güvenlik kanıtı değildir. CLI sözleşmesi argümanlar kadar stdout, stderr, exit, hata önceliği ve deterministik çıktıyı da içerir.

LogScope v1 kaynağı `code/F08_M01/LOGSCOPE_SOZLESMESI.md`; sonraki milestone'lar eski kanıtı değiştirmeden farklarını açıklar. Üretim kapanışı öğrencinin tasarım becerisini başardığı anlamına gelmez.
