# F04_M04 — Küçük uygulama çözümü

[[F04_M04]] · [[CALISMA_DUZENI]]

Denetim atamadan önce yapılır: başarısız setter eski değeri korur. Kurucu da aynı setter'ı çağırdığı için kurma ve değiştirme sınırı ayrışmaz. initial 0 ve 10 geçerli; -1 ve 11 geçersizdir. value yazılabilir, isSilent yalnız okunabilir ve her okumada mevcut değerden hesaplanır. main çıktısı başlangıçla aynı 10/true olur; farkı gösteren şey yanlış girdilerin reddidir.

Alternatif: ortak bir doğrulama fonksiyonunu kurucu ve setter'da çağırmak. İki ayrı kopya if, sınır değişince ayrışma riski taşır. Bu küçük modelde setter üzerinden ortak yol yeterlidir. Aynı library içindeki kod _value alanına erişebilir; library içi güvenilir kod sınırıdır, sınıf başına gizlilik değildir.

Bağımsız ödevin çözümü burada verilmez. Teknik doğrulama code/F04_M04/verify.py içindedir; öğrencinin try/catch yazması bu modülün önkoşulu değildir.
