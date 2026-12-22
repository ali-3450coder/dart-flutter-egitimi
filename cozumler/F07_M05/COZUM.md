# F07_M05 küçük uygulama çözümü

encodeCounter yalnız bir işaretsiz16-bit sayıyı little-endian iki byte'a yazar.0..65535 guard'ı yazmadan önce çalışır; aralık dışı değer sessizce daraltılmaz.4660=18×256+52, little sırada[52,18].0 ve65535 iki uçtur. ByteData.sublistView yeni byte kopyalamaz; yeni Uint8List bu fonksiyonun kendi depolamasıdır.

Alternatif, format big olsaydı Endian.big kullanmak olurdu; okuyanla yazanın sözleşmesi aynı olmalıdır. Elle byte beklentisi, iki yanlış tarafın aynı sonucu verdiği roundtrip yanılgısını azaltır. Bu çözüm paket header/payload parser'ı içermez. Bağımsız görev öğrencinin ogrenci/calisma/F07_M05 alanında kalır.
