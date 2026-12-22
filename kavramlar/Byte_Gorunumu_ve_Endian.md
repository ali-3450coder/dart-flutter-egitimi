# Byte görünümü ve endian

İlk öğretim [[F07_M05]] · [[MOC_Dart]]. · İlgili: [[UTF8_JSON_CSV_Katmanlari]] (byte/endian temsiliyle UTF-8→JSON/CSV katman sınırının aynı "temsil ≠ yorum" ilkesini paylaşması)

Uint8List sabit uzunlukta0..255 byte tutar; aralık dışı int'in alt8 bitini saklamak clamp veya doğrulama değildir. ByteData aynı byte'ları sayısal alan yorumuyla okur/yazar. getUint16/setUint16 varsayılanı Endian.big; protokol sırasını açık seç.

ByteData.view buffer başlangıcına göre byte offset ve uzunluk alır. Başka görünümün buffer'ını kullanırken offsetInBytes/lengthInBytes değerlerini koru; ByteData.sublistView bunu hesaplar, start/end girdi eleman indeksleridir ve end dışlanır. Görünüm paylaşır, Uint8List.fromList kopyalar. Küçük görünüm büyük buffer'ın ömrünü uzatabilir.

UTF-8 byte sayısı, String'in UTF-16 length'i ve Unicode kod noktası sayısı farklıdır. Katı decode bozuk/kesilmiş byte'ı FormatException ile reddeder; replacement görüntüsü onarım değildir. UTF-8 decoder başlangıç BOM'unu atabilir; biçimin BOM politikasını ayrıca belirt. [[UTF8_JSON_CSV_Katmanlari]].
