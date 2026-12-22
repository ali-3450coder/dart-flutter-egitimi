# List, indeks ve değişebilirlik

İlk öğretim: [[F02_M05]] · [[MOC_Dart]]. · İlgili: [[Deger_Esitligi_ve_Immutable_Model]] (final bağ ile içerik değişebilirliği ayrımı, değer eşitliği/immutable model tartışmasında da geçerlidir)

List sıralı ve tekrar kabul eden koleksiyondur. Mevcut öğeye erişim 0 <= indeks < length sınırındadır; insert için length de geçerli ekleme konumudur.

final değişken bağı ile nesnenin değişebilirliği farklıdır. Sabit uzunluklu liste mevcut öğeyi değiştirebilir; büyüyen liste ekleme/silme yapabilir; List.unmodifiable dış listeyi değişime kapatır. List.of dış kabı kopyalar; iç değişebilir nesneler paylaşılır. List.filled aynı doldurma nesnesini tekrar kullanır. İndeks kontrolü ve yineleme sırasında uzunluğu koruma, veri kaybı ve çalışma zamanı hatalarını önler.
