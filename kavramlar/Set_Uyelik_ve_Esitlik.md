# Set, üyelik ve eşitlik

İlk öğretim [[F02_M06]] · [[MOC_Dart]]. · İlgili: [[Map_Anahtar_Deger]] (anahtar/öğe eşitliği, Map'in anahtar sözleşmesiyle aynı hash disiplinini paylaşır)

Set aynı eşitlik kuralına göre benzersiz öğeleri tutar. add yeni üyede true, önceden bulunan üyede false verir. contains üyeliği sınar. Literal Set ekleme sırasıyla yinelenir; bütün Set uygulamalarının sırası aynı değildir ve Set [] indeks işleci sunmaz.

Standart hash tabanlı kümelerde eşitlik ile hashCode uyumlu olmalıdır: eşit öğelerin hash değerleri eşittir; aynı hash eşitliği kanıtlamaz. İki ayrı normal Set için == içerik karşılaştırması değildir. Uzunluk eşitliği ve containsAll birlikte, aynı üyelik semantiğine sahip bu örnek kümelerde içerik eşitliğini sınar. Özel sınıf eşitliği sonraki nesne modeli fazındadır.
