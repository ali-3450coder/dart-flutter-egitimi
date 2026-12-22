# Bağlam bütçesi çözümü

Önce hatalı değerleri reddet. Pencere pozitif, girdi ve rezerv sıfır veya daha büyük olmalı. Rezerv pencereye sığmalı. Ardından pencerenin rezerv dışındaki kısmını hesapla ve girdiyi bu kapasiteyle karşılaştır. Eşitlik sığar.

Geçerli değerlerde toplamı pencereyle karşılaştırmak da aynı kararı verir. Farkı kullanmak, toplamda kullanılan sayı türünün üst sınırına ulaşma riskini önler.

Bu dizinde `dart check.dart` komutuyla test et.
