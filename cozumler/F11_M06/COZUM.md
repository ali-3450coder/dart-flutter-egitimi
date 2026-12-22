# F11_M06 küçük uygulama çözümü

[[F11_M06]] başlangıcı mode için yalnız boşluk kontrolü yapar; other değeri detail olur.
lib/routing.dart çözümü short/full izin kümesini zorunlu kılar ve diğerini LessonPath.error yapar.
Hata URI'si korunur; key ve görünüm güncel route verisinden üretilir. Bilinmeyen modu sessizce short'a
çevirmek bu görevin sözleşmesini bozardı. Alternatif bir ürün böyle bir normalizasyonu seçebilir,
fakat o kararın URL, metin ve test beklentisi açıkça değiştirilmelidir; burada geçersiz giriş reddedilir.
Değişiklik öğrenci kopyasında yapılır. Aynı router_test.dart başlangıçta RED, çözümde GREEN bekler.
Bu not bağımsız Kitap kataloğu ödevinin çözümü değildir.
