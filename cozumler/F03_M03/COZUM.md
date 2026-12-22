# F03_M03 — Çözüm gerekçesi

Önce [[F03_M03]] ödevini kendi kopyanda çöz. recipient ve note çağrıda zorunlu bulunur; yalnız note null kabul eder. copies verilmezse 1 olur. copies <= 0 iş kuralında reddedilir; int türü pozitifliği garanti etmez. note ?? yalnız null için yedek metin seçer, boş String korunur. Adların sırası değişse de eşleşme adla yapılır.

Alternatif olarak note isteğe bağlı String? olabilirdi; fakat bu durumda çağıranın bilinçli olarak not seçip seçmediği zorunlu tutulamazdı. Bu ödev açıkça note vermeyi istediğinden required kullanılır. required ile varsayılan değeri aynı girişte birleştirme; zorunlu girdinin eksik bırakılmasına izin verilmez.
