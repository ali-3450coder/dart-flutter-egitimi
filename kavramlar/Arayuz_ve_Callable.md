# Arayüz ve çağrılabilir nesne

İlk öğretim: [[F04_M06]] · [[MOC_Dart]] · İlgili: [[Fonksiyon_Tipi_ve_Callback]] (call tear-off'u, fonksiyon tipi sözleşmesine bağlanan çağrılabilir nesne örneğidir)

Interface, nesnenin desteklediği instance API sözleşmesidir. abstract doğrudan örneklemeyi engeller; abstract interface class dış library'lerin uygulama sözleşmesi olarak kullanabildiği tür sunar. implements gövdeyi miras almaz; gövdeli üyeler dahil gereken instance üyelerini sağlar. Aynı adlı yöntemler tek başına nominal alt tür ilişkisi kurmaz.

call yöntemi nesneye parantezle çağrı sözdizimi sağlar. Uygun fonksiyon tipi gereken bağlamda nesnenin call tear-off'u kullanılabilir; bu dönüşüm nesnenin kendisini Function alt türü yapmaz. Object türüne daraltılmış API'de çağrı görünmez; statik tür ve imza önemlidir.
