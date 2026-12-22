# Flutter responsive adaptive ve input

İlk öğretim [[F10_M08]]. · İlgili: [[Semantics_Odak_Kontrast_ve_Ekran_Okuyucu]] (Semantics rol/etiket/eylem kanıtının erişilebilirlik notunda derinleşmesi)

LayoutBuilder yerel parent constraints; MediaQuery.sizeOf en
yakın miras görünüm verisidir. Pencere1000/yerel320 olabilir. Breakpoint içerik bütçesidir.
SafeArea sistem payı, Padding tasarım boşluğudur. TextScaler ölçek, Directionality yön,
EdgeInsetsDirectional start/end boşluk kararını taşır. Ölçeği kapatmak responsive çözüm değildir.
Hover/focus/activation farklı; mouse/keyboard/touch aynı iş eylemine erişmelidir.
Semantics rol/etiket/eylem testi ekran okuyucu konuşma kanıtı değildir. Native gelenekler
webden doğrulanamaz. Fazın çözümsüz görevi exercises/F10_M08/FAZ_KABUL.md; üretim öğrenme değildir.
