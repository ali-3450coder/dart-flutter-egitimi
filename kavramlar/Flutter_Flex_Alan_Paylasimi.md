# Flutter Flex alan paylaşımı

İlk öğretim: [[F10_M02]]. · İlgili: [[Flutter_Stack_Align_Tasma]] (flex yerleşiminin üstüne kurulan sonraki katman: Stack/Align)

Önkoşul: [[Flutter_Box_Constraints]].
Row yatay, Column düşey ana eksende sıralar; Flex direction girdisiyle yön seçer.
Önce flex dışı çocukların ana eksen boyutları çıkarılır; kalan sonlu alan flex
katsayıları oranında tahsis edilir. Expanded tight doldurur, Flexible varsayılan
loose ile daha küçük kalabilir. Kullanılmayan loose pay otomatik yeniden dağıtılmaz.
mainAxisSize parent sınırları içinde Flex'in kendi boyutunu; mainAxisAlignment
artan ana eksen boşluğunun yerini; crossAxisAlignment çapraz yerleşimi belirler.

Sınırsız ana eksende Expanded kalan sonsuz alanı dolduramaz. Hatanın kaynağını
parent zincirinde bul; sonlu alan gerekiyorsa onu sağla. İçerik boyu gerekiyorsa
min + loose ayrı tasarımdır; yalnız widget adını değiştirmek yeterli değildir.
Expanded/Flexible ile Flex arasında render parent ilişkisini bozma. Row/Column
kaydırmaz, satır kırmaz; daha fazla içerik ayrı yerleşim kararı gerektirir.
