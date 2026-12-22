# Map, anahtar ve değer

İlk öğretim [[F02_M07]] · [[MOC_Dart]]. · İlgili: [[Set_Uyelik_ve_Esitlik]] (anahtar/öğe eşitliği, aynı hash sözleşmesini paylaşan kardeş koleksiyondur)

Map<K,V> benzersiz anahtarı bir değere bağlar; K anahtar, V değer türüdür. [] anahtarla arar, bulunmayanda V? yani null döndürür. containsKey üyeliği ayrıca sınar; nullable değer varsa null sonucundan anahtarın yokluğu çıkarılamaz.

[]= yeni anahtarı ekler, mevcut anahtarın değerini günceller. entries anahtar ve değeri birlikte taşıyan MapEntry öğeleri sunar. keys/values yinelenebilir görünümlerdir. Map.of dış kopya, Map.unmodifiable dış değişiklik korumasıdır; iç nesneleri derin kopyalamaz. Normal Map == içerik eşitliği değildir.
