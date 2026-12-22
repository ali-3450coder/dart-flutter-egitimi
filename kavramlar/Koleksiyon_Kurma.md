# Koşullu koleksiyon kurma

İlk öğretim [[F02_M08]] · [[MOC_Dart]]. · İlgili: [[List_Indeks_ve_Degisebilirlik]] (koşullu kurma sonucu üretilen listenin değişebilirlik kuralları orada sürer)

Literal içindeki if bir öğeyi koşulla üretir; for bir öğe kalıbını tekrarlar. ... başka kaynağın öğelerini yayar, ...? null kaynağı atlar; iç null öğeleri elemez. Dart 3.8+ ?öğe yalnız null değeri atlar; boş metin ve sıfır kalır. Map'te ?anahtar: değer, anahtar: ?değer ve ?anahtar: ?değer biçimleri vardır.

.. cascade aynı hedefte bir dizi işlemi yapar, yöntem dönüşü üzerinden ilerlemez. Başlangıçtaki ?.. hedef null ise bütün cascade bölümünü ve argüman hesaplarını atlar. Bu, koleksiyon öğesi ? ile farklı bağlamdır. Spread dış kabı kurar; iç nesnelerin derin kopyası değildir.
