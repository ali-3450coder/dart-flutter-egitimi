# F04_M05 — Küçük uygulama çözümü

[[F04_M05]] · [[CALISMA_DUZENI]]

rank her Priority değerini açıkça karşılar; normal 1, urgent 5 olur. Varsayılan kol kullanmamak, yeni enum değeri eklenince atlanan anlamın analizde görünmesini sağlar. index'i öncelik puanı yerine kullanma: bildirim sırası iş anlamı değildir. Alternatif, enhanced enum içinde final rank alanı taşımaktır; görev switch kapsayıcılığını pekiştirdiği için burada basit enum ve ayrı fonksiyon seçilir.

Beklenen çıktı normal:1 ve urgent:5. Bağımsız Shipping ödevinin çözümü verilmez.
