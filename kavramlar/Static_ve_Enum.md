# Static ve enum

İlk öğretim: [[F04_M05]] · [[MOC_Dart]] · İlgili: [[Switch_ve_Exhaustiveness]] (enum'un kapalı değer kümesi, kapsayıcı switch'in exhaustiveness kararına temel oluşturur)

Instance üye belirli nesneye aittir; static üye sınıf adıyla kullanılır ve bir this alıcısı taşımaz. Değişebilir static durum aynı isolate içindeki kullanıcılarca paylaşılır; kalıcı veritabanı veya bütün süreçler arasında sayaç değildir.

Enum sabit ve kapalı değer kümesidir. values bildirim sırasındaki değerler, index sıfırdan konum, name kaynak adıdır; sıra ve ad değişebileceğinden dış veri sözleşmesini bunlara körce bağlama. Enhanced enum final alan, const kurucu ve yöntemle her sabit değere anlam ekler. Kapsayıcı switch bütün değerleri karşılar.
