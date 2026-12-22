# String ve Unicode

İlk öğretim [[F01_M03]], harita [[MOC_Dart]], önceki [[UTF8_Giris_Cikis]]. · İlgili: [[UTF8_JSON_CSV_Katmanlari]] (String'in UTF-16 temsili, byte→UTF-8→String katmanlı ayrıştırmanın üst düzey karşılığıdır)

String değişmez UTF-16 kod birimleri dizisidir. String değişkenine yeni metin atamak, eski metin nesnesini yerinde değiştirmek değildir. Interpolation (metne ifade yerleştirme), `$name` veya `${count + 1}` değerlerini metin oluşturulurken alır; sonradan değişken değişse de önceki String kendiliğinden güncellenmez.

Kaçışlar normal literal içinde özel anlam taşır: `\n` satır sonu, `\t` sekme, `\\` ters bölü çizgisi. `r'...'` raw literalinde kaçış ve interpolation uygulanmaz. Raw literal tırnak sınırlayıcısını ortadan kaldırmaz.

`length` UTF-16 birim sayısı, `runes.length` Unicode kod noktası sayısıdır. Grapheme cluster (grafem kümesi), kullanıcının tek karakter gibi algıladığı birimdir; birden fazla kod noktası içerebilir. Ne length ne runes.length genel grafem sayacıdır. UTF-8 dosya/giriş kodlamasıyla String'in UTF-16 mantıksal gösterimini karıştırma. Grafem bölütleme bu modülde uygulanmaz; hazır algoritma/kütüphane sonraki ilgili derste ayrıca değerlendirilmelidir.
