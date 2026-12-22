# Çözüm gerekçesi

Favori yalnız _StateLabState içinde değişir. DetailPanel değeri alır, callback ile niyet bildirir. Adet ayrı değişken değildir; bool üzerinden hesaplanır. Açıklama panelin State nesnesindedir: kaldırılıp yeniden kurulunca kapanır. Alternatif olarak açıklama üstte tutulabilir; fakat gereksinim ömrünü uzatmadığı için bu örnekte gereksiz sahiplik genişlemesidir. Kalıcı depolama yoktur.

Bağımsız ödevin temizleme düğmesi favoriyi false değerine atar. Toggle kullanılmaz: aynı temizleme isteği tekrarlanınca seçimi geri açmamalıdır (idempotent davranış). Yerel açıklamaya dokunmaz. Ek widget testi iki temizleme, açık açıklama ve kapalı detay koşullarını sınar.
