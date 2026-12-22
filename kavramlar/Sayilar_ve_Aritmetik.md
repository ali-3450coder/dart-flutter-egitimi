# Sayılar ve aritmetik

İlk öğretim [[F01_M02]], önkoşul [[Deger_Degisken_Atama]], harita [[MOC_Dart]]. · İlgili: [[Deger_Esitligi_ve_Immutable_Model]] (sayısal değerlerin eşitliği/hash davranışı, bu modelin temel örneğidir)

`int` tam sayı, `double` ikili kayan noktalı sayı, `num` ikisini kabul eden ortak sayısal tiptir. `/` double sonuç, `~/` sıfıra doğru kesilmiş int bölüm, `%` sıfır olmayan bölenle negatif olmayan modulo verir. Negatif sayılarda modulo ile işaretli kalan kavramını karıştırma.

`count++` değişkeni artırır ama ifadenin değeri eski sayıdır; `++count` artırılmış sayıyı verir. Tek başına satırda ikisi de sayıyı bir artırır. İç içe yan etkili ifadeler yerine küçük adımlar seç.

Windows native int bu derste 64 bit işaretli davranışla sınandı; JavaScript hedefindeki int hassasiyeti aynı değildir. double ondalık kesirleri her zaman tam temsil etmez. Doğru tip, doğru iş kuralının veya taşma kontrolünün yerine geçmez. Ayrıntılı örnekler ve sınır kanıtları modüldedir; web davranışı kaynakla açıklanmış teori, çalıştırılmış web testi değildir.
