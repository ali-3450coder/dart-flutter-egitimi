# F15_M05 küçük uygulama çözümü

submit girişinde `if (busy) return;` bulunur. busy ilk await öncesi true yapıldığı için aynı frame ikinci callback servis sınırına ulaşmaz. Sadece onPressed null yeterli değildir; eski frame ikinci tap alabilir.

Çözüm projesi bu dizindedir. Android hedefini flutter devices ile seç; flutter pub get --offline sonrasında `flutter test integration_test/save_flow_test.dart -d emulator-5554 --reporter=expanded` çalıştır (kendi cihaz kimliğini kullan). S1 tek çağrı/tek kayıt, S2 hata sonrası0 ve retry sonrası1 ister. Gerçek stdout/exit üretim raporundadır; bu metin koşum onayı değildir.

Alternatif olarak kayıt mantığı ayrı controller'a alınabilir; bu küçük senaryoda ek katman gereksizdir. Sunucuya giden kritik işlemlerde client guard'a ek sunucu idempotency gerekir. Bağımsız ödevin çözümü burada yoktur.
