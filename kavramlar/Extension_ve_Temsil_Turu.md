# Extension ve temsil türü

İlk öğretim: [[F04_M11]]. Statik tür/dynamic köprüsü: [[F04_M07]]. Library: [[F04_M09]]. · İlgili: [[Arayuz_ve_Callable]] (extension type'ın temsil üzerindeki statik API'si, arayüzün sunduğu sözleşme biçimine benzer)

Extension üyeleri statik tür ve görünür adaylarla seçilir; instance üyeleri önceliklidir. Explicit named extension uygulaması istenen gövdeyi seçer, nesne kurmaz. show/hide bildirim adlarını süzer; import prefix'i örtük extension adaylığını tek başına kapatmaz.

Extension type temsil üzerinde ayrı statik API sunar; runtime'da ayrı wrapper türü yoktur. Varsayılan temsil API'si otomatik açılmaz. implements temsilin kendisini veya geçerli üst sözleşmesini açabilir; ters yönde raw temsil ataması otomatik geçerli olmaz.

Constructor doğrulaması as cast veya is testiyle çalıştırılmaz. Private constructor runtime erasure'ı kaldırmaz. Domain doğrulaması için gerçek kurma/doğrulama işlemi çağrılmalıdır. Gerçek örnek: code/F04_M11; ret ve bypass tanılarını görmek için `python -X utf8 -B code/F04_M11/verify.py risk` çalıştır.
