# F03_M05 — Çözüm gerekçesi

Önce [[F03_M05]] ödevini kendi kopyanda yap. IntPredicate bir int alıp bool döndüren fonksiyon türünün adıdır. selectValues yalnız dolaşma ve sonuç listesi oluşturmayı yönetir; hangi değerin seçileceğini predicate belirler. predicate(value) bir kez çağrılır; true ise değer eklenir. Boş liste gövdeyi hiç çalıştırmaz ve boş yeni liste döner. Kaynak listeye yazılmaz; seçilen öğelerin sırası ve tekrarları korunur.

isPositive adı parantezsiz aktarılır. Adsız çift sayı koşulunda % 2 kalanı, == 0 çiftliği sınar. Alternatif values.where(predicate).toList() biçimidir; [[F02_M09]] tembel Iterable dönüşümünü kullanır. Bu çözüm çağrı noktasını görünür tutmak için döngü seçer.
