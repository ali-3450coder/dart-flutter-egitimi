# Küçük uygulama

CleanLabel, alıcı String'in trim sonucunu köşeli ayraçlarla sarar. this yazılmasa da trim alıcının yöntemidir. ItemId.label temsil değerinden ürün etiketini üretir. CleanLabel çağrısı label(), ItemId getter erişimi label biçimindedir.

Alternatif olarak sıradan bir String biçimlendirme fonksiyonu kullanılabilir; çağrı sayısı azsa bu daha açık olabilir. Extension type'ın runtime doğrulama/gizlilik duvarı olmadığı unutulmamalı. Bağımsız ödev çözümü verilmez.
