# F00_M06 — Küçük uygulama çözümü

Bu klasör çalıştırılabilir çözüm paketidir. [[F00_M06]] E01/E02/P01 tam kaynak yapısını anlatır; değişen tek davranış lib/message.dart içindeki print metnidir.

Çözümde greet fonksiyonu Kaynaklar düzenli. yazar. main, package:first_package/message.dart adresinden aynı adı kullanır; giriş kodunun kütüphanenin çıktı metnine bağlı olmaması sorumluluk ayrımını korur. Bu dizinde pub get --offline ve run bin/main.dart komutlarıyla gerçek koşum 0 ile tamamlandı.

Alternatif olarak metni bin içine taşımak çalışabilir, fakat bu alıştırmanın sorumluluk ayrımını ortadan kaldırır; seçilmedi. Bu bağımsız kopya ödevinin hazır çözümü değildir.
