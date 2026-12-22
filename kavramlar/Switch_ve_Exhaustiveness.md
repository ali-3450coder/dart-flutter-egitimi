# switch ve bütün olasılıkları kapsama

İlk öğretim: [[F02_M02]]. · İlgili: [[Pattern_Eslesme_ve_Guard]] (switch deseninin guard/pattern switch ile genişlemesi burada başlar)

Switch deyimi seçilen gövdede işlem yürütür; switch ifadesi seçilen dalın değerini üretir. Dallar yukarıdan aşağı denenir. Desen, değerin hangi yapıya/koşula uyduğunu tanımlar; when ek bool koşuldur. when yanlışsa sonraki dallar denenir. _ gelen değeri bağlamadan kabul eden joker desendir. Exhaustiveness, gelen her olası değer için bir dal bulunmasıdır; iş kuralının doğruluğunu kanıtlamaz. bool? için null ayrıca bir olasılıktır.

[[If_Else_ve_Kapsam]] · [[MOC_Dart]]
