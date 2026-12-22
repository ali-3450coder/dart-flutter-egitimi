# Iterable, tembellik ve maliyet

İlk öğretim [[F02_M09]] · [[MOC_Dart]]. · İlgili: [[Fonksiyon_Tipi_ve_Callback]] (map/where callback'i, fonksiyon tipi sözleşmesine uyan bir değerdir)

Iterable sıralı öğe sunar; her Iterable [] indeks erişimi sunmak zorunda değildir. map/where/expand yeni sonuçları istendikçe hesaplar; toList bunları hemen tüketip liste yapar. Aynı tembel sonucu yeniden gezmek callback'leri yeniden çalıştırabilir ve kaynak değişmişse farklı sonuç verebilir.

fold başlangıç değeriyle tek sonuç biriktirir. any ilk true, every ilk false sonucunda durur; boşta sırasıyla false ve true verir. indexed öğeleri sıfır tabanlı indeks ve değer içeren (int,T) record çiftlerine dönüştürür. O(n) öğe sayısıyla doğrusal, O(n²) iki bağımlı taramayla karesel büyüme modelidir; saniye ölçümü değildir.
