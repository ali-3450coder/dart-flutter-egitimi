# F09_M06 çözüm gerekçesi
Küçük uygulamada _status değişimi senkron setState callback'i içinde yapılır;
yalnız atama framework'e yeniden build planlatmaz. await callback dışında kalır.
mounted guard kaldırılmaz: biten Future iptal edilmiş değildir, ayrılmış State'e
sonuç uygulanması engellenir. Pending Future başlangıç içindir, her label/theme
güncellemesinde yeniden başlatılmaz.
Bağımsız ödevde LifecycleApp ve LifecyclePanel'e isteğe bağlı final String suffix
alanı ve boş String varsayılanı eklenir; üst uygulama panel'e aktarır. build yalnız
widget.suffix değerini mevcut etiketin sonuna ekler. Varsayılan boş olduğundan
hazır testlerin çağrı ve etiketleri bozulmaz. State içine kopyalamak gerekmez:
didUpdateWidget sonrası build güncel widget.suffix alanını zaten okuyacaktır.
