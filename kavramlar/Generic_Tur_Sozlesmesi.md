# Generic tür sözleşmesi

İlk öğretim: [[F04_M12]]. · İlgili: [[Extension_ve_Temsil_Turu]] (generic bound sözleşmesi, extension type'ın temsil türü sınırlamasıyla aynı disiplini paylaşır)

T aynı tür ilişkisini birçok API noktasında korur; bound kullanılabilir API'yi sınırlar. Object null olmayan, num sayısal sözleşmedir. F-bound T ile Comparable<T> ilişkisini kurar.

Dart generic bilgisi runtime'da korunur. Covariant liste ataması alias oluşturabilir; yanlış yazım runtime'da reddedilir. Function parametreleri contravariant, dönüşleri covariant yerine geçer. covariant override daraltması ayrı bir runtime kontrol tercihidir.

as nesnenin türünü sınar; cast<T>() bağlı, gecikmeli denetlenen görünüm; List<T>.from geniş girdiden eager denetlenen kopya; List<T>.of türü belli Iterable<T>'den kopyadır. Hiçbiri otomatik metin parsing veya derin kopya değildir.
