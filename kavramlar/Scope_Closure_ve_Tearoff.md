# Scope, closure ve tear-off

İlk tam öğretim [[F03_M06]], önce [[Fonksiyon_Tipi_ve_Callback]]. · İlgili: [[Saflik_ve_Yan_Etki]] (closure'ın yakaladığı durum, saf fonksiyon/yan etki tartışmasının temel örneğidir)

Lexical scope (sözcüksel kapsam), adın görünürlüğünün kodun yazıldığı bloklara göre belirlenmesidir. İç blok dıştaki adı okuyabilir; dış blok içteki yerel adı göremez. Aynı isimli iç bildirim dış adı gölgeler, dış değişkene atama yapmış olmaz.

Closure (çevresini yakalayan fonksiyon), yazıldığı çevredeki değişkenlere erişimini korur. Değişkenin o anki değerinin otomatik kopyası değildir; aynı yakalanan bağın sonraki değerini görebilir. Fabrikanın ayrı çağrıları ayrı yerel durumlar üretir; aynı dönen fonksiyona iki ad vermek durumu kopyalamaz.

Tear-off, mevcut fonksiyon/metot çağrısını yapmadan onun çağrılabilir değerini almaktır. word.toUpperCase metodu o anda seçilen String nesnesine bağlıdır; () => word.toUpperCase() ise çağrıldığında word bağını okuyan yeni closure'dır. Eşdeğer görünen kısa yazımlar durum değişince farklı sonuç verebilir.
