# Çözüm gerekçesi

Küçük uygulama repository içinde kuruş değerini 100 ile bölerek lira üretir; UI veya kaynak biçimi değiştirilmez. Bağımsız ödev readProductsAtMost(limitLira) sorgusudur: hazır dönüşüm/validasyon tekrar kullanılmalı, sınır <= ile dahil edilmeli, yeni sonuç unmodifiable olmalı. Kaynak filtrelenip kaybedilmez. Alternatif döngü ile sonuç toplamak da sözleşmeyi karşılar; aynı dönüşüm kodunu ikinci metoda kopyalamak bakım riskidir. Bu ek sorgu repository testiyle doğrulanır, gerçek UI davranışı iddiası yoktur.
