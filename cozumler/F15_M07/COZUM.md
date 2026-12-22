# F15_M07 küçük uygulama çözümü

recordFailure girişinde alan sayısı2 olmalı ve her key code veya latencyMs olmalıdır. Aykırılıkta rejected artırılıp false dönülür. Unknown alan adı/değeri hata mesajına yazılmaz. Çözüm bu dizindeki lib/product_log.dart dosyasındadır.

Starter Authorization ekstra alanını kabul ediyordu; mevcut sabit çıktı şeması o alanı dışarı yazmıyor olsa da giriş sözleşmesi bozuktu. Ret şartını testten silmek çözüm değildir. Caller correlationId'yi regex ile temizlemek yerine hiç kabul etmiyoruz; op-N içeride üretiliyor ve sadece bu nesneye yereldir.

Bu dizinde dart test/check.dart, dart bin/demo.dart ve dart analyze --fatal-infos lib bin test çalıştır. Başarılı denetim ALL_CHECKS_PASSED verir. Bağımsız cancelled ödevinin çözümü burada yoktur.
