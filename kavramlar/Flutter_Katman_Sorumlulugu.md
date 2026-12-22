# Flutter katman sorumluluğu

İlk öğretim: [[F09_M01]]. · İlgili: [[Flutter_UI_Repository_Service_Sorumlulugu]] (katman sorumluluk sınırının uygulama mimarisi katmanlarında tekrarı)

Uygulama ürün kararını, framework UI düzenini,
engine düşük seviyeli çizimi, embedder OS bağlantısını üstlenir. OS izin kararının
kaynağıdır; Flutter katmanı değildir. Bunlar sorumluluk sınırıdır, hata mesajından
otomatik tanı çıkaran kural değildir. Giriş ve çizim farklı yönlerde düşünülür.
Saf Dart Map testi cihaz veya renderer kanıtı vermez. Web için native platform
şemasının ayrıntıları aynen varsayılmaz. Resmî kaynaklar ve uygulama F09_M01'de.
