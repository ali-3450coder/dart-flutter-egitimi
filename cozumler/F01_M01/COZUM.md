# Küçük uygulama çözümü

`score` ilk olarak 12'ye başvurur; `initialScore = score` aynı andaki sayıya başvuruyu saklar. `score = 30` yalnız score'un başvurusunu değiştirir. İlk çıktı 12, ikinci çıktı 30 olur. İki değişken kalıcı bir hesap bağıyla bağlanmadığı için eski sonuç korunur.

Alternatif: ikinci değişken yerine 12'yi doğrudan yazdırmak aynı örnek çıktısını verir; ama başlangıç değerini saklama gereğini karşılamaz. Başlangıç değeri değişince yazdırılan sabiti de elle düzeltmek gerekir. Buradaki iki değişken farklı sorumluluk taşır: ilk değer ve güncel değer.

Bu çözüm yönlendirmeli uygulamaya aittir; bağımsız ödevin hazır cevabı değildir.
