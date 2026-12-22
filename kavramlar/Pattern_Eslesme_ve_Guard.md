# Patterns, guard ve pattern switch

İlk tam öğretim: [[F03_M08]]. · İlgili: [[Record_ve_Parcalama]] (record destructuring, pattern eşleşmenin temel yapı taşıdır)

## 5. Arka planda ne oldu?

Bildirim/atama bağlamında (M07) şeklin uyacağı beklentisi vardır; eşleşme bağlamı olan if-case/switch ise başarısızlığı normal seçim sonucu olarak ele alır. Örneğin eksik Map anahtarı if-case içinde false yoluna gider; doğrudan destructuring bildiriminde StateError oluşabilir. Nullable bir alt desen eksik anahtarı var etmez. Dış veri için refutable (başarısız olabilen) eşleşmeyi if-case içinde kullan.

Object pattern getter okur; getter hata fırlatırsa bunu otomatik ret sonucuna çevirmez. Yan etkili getter'a dayanan eşleşme sırasını iş kuralı yapma. Map fazladan anahtar kabul ederken record bütün şekli ister. İki alanlı record deseni üç alanlı record'a uymaz. Guard'lı int kolu bütün int değerlerini kapsamaz; eksi/sıfır dalları ayrıca ele alınmalı veya _ bulunmalıdır. Daha genel kolu öne koymak özel kolun erişilmesini engelleyebilir.

[[MOC_Dart]]
