# Küçük uygulama çözümü
Başlangıç ADD COLUMN ifadesi DEFAULT 1 seçerek eski kitapları arşivli sayar. Ürün sözleşmesi eski kitapların aktif kalmasıdır: DEFAULT 0 seçilmelidir. NOT NULL eski kaydın alanını belirsiz bırakmamak içindir; CHECK yalnız 0 ve1 değerlerini kabul eder.

Transaction yanlış ürün kararını doğru karara dönüştürmez; yalnız değişiklikleri atomik uygular. Alternatif, nullable sütun ekleyip açık backfill UPDATE yapmak olabilir; bu basit ve bütün eski kayıtlarda aynı politika için DEFAULT0 yeterlidir. Bağımsız V3 ödevi çözülmemiştir.
