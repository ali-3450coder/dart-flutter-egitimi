# Bounded JSONL akışı

İlk öğretim: [[F08_M03]]. · İlgili: [[F24_M06_WebSocket_ve_Geri_Basinc]] (sınır dolmadan büyümeyi durdurma ilkesi, ilerleyen fazda WebSocket geri basıncında aynı şekilde uygulanır)

Chunk kaynak olayının byte parçasıdır; satır veya UTF8 karakter sınırı değildir. Bounded framing, LF/CRLF'yi byte düzeyinde ayırıp payload büyümeden satır/dosya/satır sayısı sınırını denetler. Sonlandırıcı sonrası boş buffer EOF'ta yeni kayıt değildir; boş fiziksel satır ise gerçek kayıttır.

Sıra: byte→fiziksel satır→strict UTF8→JSON→alan schema→sayım→filtre. BOM strict decode tarafından yine de atılabilir; prefix kontrolü decode'dan önce gerekir. Runes surrogate çiftini birleştirir ama eşsiz surrogate ayrıca reddedilmelidir. accepted filtre öncesi, matched ve level sayaçları filtre sonrası artar.

Buffer sınırı toplam RAM/RSS kanıtı değildir; upstream chunk ve decode/JSON nesneleri ayrıca bulunur. await for/async* zinciri bütün dosyayı listeye toplamaz; iptal/errorevent kaynak sahipliği açısından ayrıca test edilir. M03 ilk bozuk kayıtta fail-closed ara aşamadır, nihai kısmi başarı F08_M04 konusudur.
