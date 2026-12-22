# Flutter metin font ve görsel

İlk öğretim [[F10_M07]], paketleme temeli [[F09_M02]]. · İlgili: [[Flutter_Responsive_Adaptive_ve_Input]] (text scaling ve RTL'in bu modülde devam ettiği not metninde açıkça belirtilir)

TextStyle görsel tercih;
parent kısıtları gerçek alanı belirler. maxLines satır sayısı, overflow taşma politikasıdır;
ellipsis sonlu genişlik ihtiyacını kaldırmaz. semanticsLabel alternatif erişilebilir metindir.

Font family pubspec kaydıyla yerel dosyayı seçer; fallback eksik glyph için sıra sunar,
her dil ve platformda aynı görünüm garantisi değildir. Font lisansı kaynakla taşınır.
Image.asset kaynak boyutuyla görünür alanı ayırır. contain tamamını sığdırır; cover oranı
koruyup hedefi doldururken kaynak kenarlarını dışarıda bırakabilir. errorBuilder hata yedeği,
frameBuilder ilk kare için statik hazırlık görünümüdür. Image.asset loadingBuilder almaz;
Image genel kurucusundaki artımlı byte loading farklı sözleşmedir. Kontrollü callback testi
gerçek stream ilerlemesi kanıtı değildir. Text scaling ve RTL fazın F10_M08 devam kapsamıdır.
