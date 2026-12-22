# Kurucuyla tutarlı başlangıç

total initializer list içinde parametrelerden hesaplanır; final alanı gövdede yeniden atamak gerekmez. this.unitPrice/this.quantity alanları başlatır; initializer ifadesindeki aynı adlar parametre değerleridir. Normal kurucu fiyat 0 ve adet 1 sınırlarını kabul eder, negatif fiyat veya sıfır/negatif adedi ArgumentError ile reddeder.

free adlı kurucu da bağımsız bir kurma yoludur; normal kurucunun gövdesi otomatik çalışmaz. Bu yüzden adet kontrolü onda da bulunur. F04_M03'te yönlendirme aynı kontrolü paylaşma olanağı verecek. Alternatif olarak gövde öncesi doğrulayan yardımcı fonksiyon kullanılabilir; fakat şimdiki küçük modelde açık koşullar daha kolay izlenir. assert kullanmak tek başına her çalıştırma kipinde doğrulama sağlamaz. Bağımsız ödevin çözümü verilmez.
