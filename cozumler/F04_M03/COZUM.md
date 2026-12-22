# Factory ile hazırlama

fromText normalizasyonu nesne kurulmadan yapar: trim sonucunu kontrol eder, boşsa throw, değilse Label döndürür. const kurucu imkânı her çağrıyı constant yapmaz; yerel text const ifade olmadığı için factory dönüşündeki Label(text) olağan nesne kurar.

empty yönlendirmesi this('') ile aynı sınıfın asıl kurucusunu kullanır. const çağrılar aynı sabit nesneye kanonikleşir. Alternatif: trim ve ret işlemini bir yardımcı fonksiyona taşıyıp initializer'da kullanmak; ancak çağıran için fromText amacı daha görünürdür. Raw Label('') hâlâ geçerlidir: boş olmama kuralı yalnız fromText girişinin sözleşmesidir. Bağımsız ödev çözümü değildir.
