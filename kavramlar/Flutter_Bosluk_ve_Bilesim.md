# Flutter — Boşluk ve bileşim

İlk öğretim: [[F10_M04]]. · İlgili: [[Flutter_Lazy_Listeler_ve_Sliver]] (bileşim zincirinin sonraki adımı: viewport ve sliver)

Önkoşul: [[Flutter_Box_Constraints]], [[F10_M03]].
Padding çocuğa giden kısıtı boşluk kadar küçültür, sonuç boyutuna boşluğu ekler.
ColoredBox'ın içindeki Padding boyalı iç boşluk; dışındaki Padding dış boşluktur.
Container.padding ve margin bu iki niyeti tek kolaylık widget'ında birleştirir.
EdgeInsets.symmetric horizontal değeri her iki yatay kenara ayrı uygulanır.
İçerik/gövde/dış alan testte ayrı ölçülür. Sıkı parent altında içerik isteği
küçülebilir. Bileşim child girdisiyle anlamlı, küçük yerleşim kararını yeniden kullanır.
