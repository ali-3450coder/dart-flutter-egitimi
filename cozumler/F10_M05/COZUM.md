# F10_M05 — Yönlendirilmiş uygulama çözümü

ListPanel itemCount49 yerine50 olmalıdır: geçerli son indeks49'dur. scrollUntilVisible
adımını büyütmek olmayan öğeyi yaratmaz. Test hedefini48'e indirmek gereksinimi bozar.
Viewport320×300; satırlar320×50; grid iki sütun olduğundan(320-8)/2=156 genişlik,
60 yükseklik, ikinci sütun164 sağdadır. Karma akış tek viewport altında üç sliver'dır.
Alternatif sadece liste gerekiyorsa ListView.builder tek başına yeterlidir; karma
bölümler gerektiğinde CustomScrollView seçimi iç içe kaydırıcıları önler.
Lazy iddiası uzak son öğenin başlangıçta kurulu olmamasıyla sınırlı test edilir;
tam callback sayısı veya benchmark sonucu çıkarılmaz. Öğrenci yalnız ogrenci/calisma/
F10_M05 içinde çalışır. Bağımsız ödev çözümü verilmez.
