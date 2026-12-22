# Gerekçe
Uygulama çözümü lib/label_kit.dart üzerinden yalnız label adını açar. bin/main.dart package URI ile bu sözleşmeyi kullanır; uygulama gövdesini kopyalamaz.

Ödev için ayrı alternatif: format.dart uygulaması ve api.dart export cephesi kur; ikinci library aynı format adını veriyorsa iki import için ayrı prefix seç. show ile yalnız gerekli fonksiyonu açmak yüzeyi küçültür; hide yeni public adlar eklenince onları otomatik dışlamaz.

Ödev çözümü bin/report.dart girişindedir. report_api.dart yalnız format export eder; internalFormat içeride public olmasına rağmen cephede görünmez. current ve legacy prefix seçimleri iki bildirimi ayırır. Legacy src import burada bilinçli öğretim karşılaştırmasıdır; kalıcı başka paket API tasarımında legacy için de public cephe seçilir.
