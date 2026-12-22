# Getirme ölçümü çözümü

Önce `take(limit)` ile sıralamadaki ilk konumları al. `toSet()` bu konumlardaki yinelenen kimlikleri bir kere sayar. `intersection(relevant)` yalnız etiketlenmiş ilgili kimlikleri tutar. `length` kesişimin eleman sayısını verir. Önce tekilleştirmek, tekrarların ardındaki sonuçları sınırın içine kaydırır ve farklı ölçüm yapar.

Bu dizinde `dart check.dart` çalıştır.
