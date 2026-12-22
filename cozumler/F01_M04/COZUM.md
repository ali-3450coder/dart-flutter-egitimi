# Küçük uygulama çözümü

Yaş 18 sınırı dahil; paid true, blocked false ise üç şart birlikte sağlanır. `!blocked`, engellenmemiş olmayı ifade eder. `&&` bütün şartları ister; `||` seçeneklerden en az birini ister ve ikisinin birlikte true olmasına da izin verir. İkinci çıktı mantık alıştırmasıdır, erişim kararı değildir.

Alternatif yaş ölçütünü ayrı `bool oldEnough = age >= 18;` değişkeninde saklayıp eligible ifadesinde kullanmaktır. Anlam değişmez, ara karar görünür olur. Bu değer de oluşturulduğu andaki koşulu tutar; age sonradan değişince kendiliğinden güncellenmez. Bağımsız ödevin hazır çözümü verilmez.
