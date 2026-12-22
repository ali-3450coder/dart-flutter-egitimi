# Fonksiyon tipi ve callback

İlk tam öğretim [[F03_M05]]. Önce [[Fonksiyon_Cagri_ve_Donus]], kullanım köprüsü [[Iterable_ve_Tembellik]]. · İlgili: [[Scope_Closure_ve_Tearoff]] (callback'in çağrıldığı an, closure'ın yakaladığı kapsamla birlikte okunmalıdır)

int Function(int), bir int alıp int döndüren fonksiyon türüdür. typedef bu türe okunabilir bir ad verir; yeni fonksiyon çalıştırmaz. f fonksiyon değeridir, f() çağrıdır ve dönüş sözleşmesindeki sonucu üretir. İşlem bekleyen yere işlemin sonucunu vermek aynı şey değildir.

Callback, çağırma yetkisini başka fonksiyona aktardığın fonksiyondur. Kendiliğinden asenkron değildir: bu modülde dış fonksiyon bitmeden callback çağrıları tamamlanır. Adsız fonksiyon (anonymous function), bildirim adı olmayan fonksiyon ifadesidir; (value) => ifade veya (value) { return sonuç; } biçiminde olabilir. Parametre türü beklenen fonksiyon türünden çıkarılabilir; bağlam yoksa açık tür kullan.
