# FieldLab P2 kaynak teslimi

## Kurulum

Windows, kurulu Python 3.11+ ve Flutter SDK gerekir. Python komutu PATH üzerinden bulunur ve yerel SQLite modülü ile çalışır. Test bağımlılıkları Flutter önbelleğinde bulunmalıdır. Veri veya servis hesabı gerektirmez.

- Bu dizinde `python -X utf8 -B flutter_check.py pubget` ile çevrimdışı çözümle.
- `python -X utf8 -B flutter_check.py analyze` ve `python -X utf8 -B flutter_check.py test` çalıştır.
- Windows masaüstü derlemesi hazır ayrı ortamda, kaynak kopyasındaki `app` dizininde `flutter create --platforms=windows --project-name fieldlab_p2 .` ile runner oluşturup özgün lib/test/pubspec değişikliklerini gözden geçir. `flutter build windows --release --no-pub` çalıştır. Kurulu C++ araç zinciri gereklidir.
- Release klasörünü bütün DLL ve veri dosyalarıyla kopyala. `storage.py` dosyasını aynı pakete ekle. `FIELDLAB_ADAPTER` ile dosyanın mutlak konumunu, `FIELDLAB_DATA_DIR` ile yazılabilir veri klasörünü ayarla. `python` komutu uygulamanın çalıştığı ortamda erişilebilir olmalı.
- Varsayılan veritabanı `%LOCALAPPDATA%/FieldLab/fieldlab.sqlite`, varsayılan yedek aynı dizindeki `fieldlab.json` dosyasıdır. Kaynak çalıştırmada `storage.py` için çalışma dizinini app yapabilirsin. Paketli çalıştırmada mutlak yolu kullan.

## Kanıt matrisi

Birim testi çatışma kararı, widget testi dar/geniş yerleşim, Tab+Enter ve canlı durum, entegrasyon testi geçici dizinde gerçek SQLite migration/yeniden açma/yedek/geri yükleme/bozuk geri yükleme ve sahipsiz kanıt rollback davranışını sınar. Widget testinde sahte depo, entegrasyon testinde gerçek Python süreci vardır. Windows release binary ve fiziksel kullanıcı kabulü ayrı kanıtlardır.

## Bakım ve bağımlılıklar

Flutter + flutter_test SDK paketleri, Python standart kütüphanesi ve onun SQLite motoru kullanılır. Üçüncü taraf eklenti eklenmez. Paket sürümleri pubspec.lock ile, SDK ve Python sürümleri teslim kaydıyla tutulur. Dağıtımda SDK ve Python ile gelen lisans bildirimleri korunur. Bu modülün kendisi bir lisans seçimi veya ürün yayını oluşturmaz.

Veri tabanı ve yedek kişisel bilgi taşıyabilir. Yolu yalnız güvenilir uygulama başlatıcısından belirle. Doğrulanmamış yedekte alanlar ve yabancı anahtarlar denetlenir. Geri yükleme bütün önceki içeriği değiştirir, kullanım öncesi eski yedeği ayrı tut. Yol, dosya erişimi ve uygulama oturumu işletim sistemi haklarına bağlıdır. İçe aktarma boyut kotası, çok kullanıcılı yazma ve gerçek uzak eşzamanlılık bu kaynak diliminin kapsamı dışındadır.
