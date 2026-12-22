# F20_M01 — Çözüm

Yönlendirilmiş uygulamada `capability.dart` dosyasına JS koşulu eklenir. Bu klasördeki `main.dart` yönlendirilmiş çalışmanın çalıştırılabilir son halidir. Derleme zamanı ayrımı, ortak giriş noktasının hedefe özel API'yi doğrudan içe aktarmasını engeller.

Bağımsız görev için örnek ayraç `;`. Her uygulamanın dönüşünde ilk alanı hedef kimliği, ikinci alanı durum olarak yaz. Windows VM çıktısı `windows;hazır`, JS çıktısı `js-uyumlu;kapalı`, doğrudan varsayılan çağrısı `varsayılan;destek-yok` olur. Bu üç satır bağımsız görev için beklenen sonuçlardır. Dosyalar yönlendirilmiş uygulamayı çalıştırır. JS koşulu kaldırıldığında ikinci kabul satırı üçüncü satırın metnini döndürdüğü için başarısız olur. Durum ve hedefi daha sonra ayrı tüketmek gerekiyorsa iki alanlı bir dönüş türü de düşünülebilir. Bu görev tek metin sözleşmesiyle kalır.
