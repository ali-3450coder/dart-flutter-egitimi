# Flutter box kısıtları

İlk öğretim: [[F10_M01]]. · İlgili: [[Flutter_Lazy_Listeler_ve_Sliver]] (box modelinden ayrı sliver sözleşmesine not metninde açıkça işaret edilir)

Parent dört sınır yollar; çocuk geçerli boyut bildirir;
parent konumu belirler. tight bir eksende min=max, loose min=0, bounded sonlu max,
unbounded sonsuz max demektir. Loose ve unbounded eşanlamlı değildir.
ConstrainedBox gelen kısıtın üzerine sınır ekler; sıkı parent'ı silemez. Center
sonlu alanda çocuğa gevşek sınır verir ve ortalar. Boyut isteği gerçek boyut
kanıtı değildir: testte getSize/getTopLeft ile ölç. Gerçek cihaz görünümü ayrı
UI kanıtı ister. Sliver sözleşmesi box modelinden ayrıdır: F10_M05 (faz planı: [[F10]]).
