# Çözüm gerekçesi

Object? kabulü tür garantisi vermez; Map deseni iki anahtarı ve değer türlerini doğrular. Guard boş ad/negatif adet için iş kuralıdır. null açık ret işaretidir; count 0 ile karıştırılmaz. Alternatif containsKey ve is kontrolleri daha çok tekrar üretir. Bu fonksiyon boşluklardan oluşan adı kabul eder; görev yalnız boş String'i reddeder.
