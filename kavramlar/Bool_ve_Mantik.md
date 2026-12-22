# Bool ve mantık

İlk öğretim [[F01_M04]], harita [[MOC_Dart]]. · İlgili: [[If_Else_ve_Kapsam]] (bool koşullar if/else dallanmasının girdisidir)

`bool` yalnız true/false değerlerini taşır. Sayı/metin otomatik doğru/yanlış kabul edilmez. `==` değer eşitliği, `!=` eşit olmama, `> >= < <=` sıralama karşılaştırmalarıdır; `=` ise atamadır. `identical(a, b)` nesne kimliğini sorgular; değer karşılaştırmasının genel yerine geçmez. Sayısal kimlik hedefe göre değişebilir.

`!a` değili, `a && b` ikisi birlikte doğru, `a || b` en az biri doğru anlamına gelir. `&&` solda false, `||` solda true görünce sağı değerlendirmez. Kısa devre sadece sonucun değil, hangi işlemin gerçekleştiğinin de kuralıdır. Koruyucu koşulu tehlikeli işlemin önüne koy; ayrıntılı koşum modüldedir.
