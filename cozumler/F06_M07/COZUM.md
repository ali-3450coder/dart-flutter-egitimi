# F06_M07 çözüm gerekçesi

main.dart 1..6 karelerini ayrı isolate'da hesaplar: 91. Üst düzey callback gereksiz closure state'ini taşımaz. error.dart hata denemesinin ayrı çözümüdür; run callback'inin ArgumentError'ı ana tarafta sahiplenilir.

ports.dart ikinci görevdir. Worker kendi kopyasına 4 ekler; 1+4+9+16=30. Ana liste [1,2,3] kalır. Negatif girişte worker StateError'ı onError ile metin/iz data mesajına dönüşür, onExit worker bitişini bildirir. Boş girişte null çıkış olup int sonuç yoktur; ana taraf yanıtsız kapanışı yakalar. finally portu kapatır. Sonucu bekleyip kapanışı hiç dinlememek, worker'ın yanıtsız çıkışında sonsuz bekleme oluşturabilirdi.

Alternatif olarak tek hesap için run seçmek daha az yaşam döngüsü kodudur. Burada port çözümü mesaj sınırını öğretmek içindir; performans üstünlüğü iddiası yoktur. Sürekli worker ve iptal/istek kimliği başka kapsamdır.
