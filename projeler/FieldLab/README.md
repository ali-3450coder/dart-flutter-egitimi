# FieldLab P2

Çevrimdışı Flutter defteri. Not, görev ve deney kaydı, kanıt etiketi, dosya kopyalama, arama ve yedek işlemleri yerel Python 3.11+ ve SQLite ile çalışır. Hesap, ağ ve sunucu gerekmez. Windows kaynak tesliminin `python` erişimi gerekir.

## Yerel koşum

Bu dizinde `python -X utf8 -B flutter_check.py pubget`, `python -X utf8 -B flutter_check.py analyze` ve `python -X utf8 -B flutter_check.py test` çalıştır. Test önbelleği daha önce hazırlanmış kurulu Flutter SDK'dan çevrimdışı çözülür. Masaüstü çalıştırma ve paket hazırlığı için [teslim yönergesi](TESLIM.md) kullanılır. Ürün kaynakları F25_M06 eğitim anlık görüntüsünden ayrıdır.

Yardımcı Flutter'ı önce `FLUTTER_BIN` tam dosya yolundan, sonra PATH üzerinden bulur. SDK başka dizindeyse bu PowerShell oturumunda `$env:FLUTTER_BIN = 'D:/araclar/flutter/bin/flutter.bat'` gibi kendi gerçek yolunu ver; global PATH değişikliği gerekmez.

## Kanıt dosyaları ve çatışma

Bir kaydı seç, yerel dosyanın yolunu yaz ve **Kanıt dosyası ekle**. Uygulama 1 MiB'a kadar dosya baytını SQLite içine kopyalar. Defterde en fazla 16 kanıt dosyası tutulur. Dosya listesindeki kopyalama eylemi, yol alanında açıkça girilen yeni konuma baytları çıkarır ve mevcut dosyanın üstüne yazmaz. Kaldırma eylemi yalnız deftere alınan kopyayı siler. İlk kaynak dosya uygulamaya bağlı kalmaz.

Yedek biçimi v3, ekleri Base64 olarak içerir. Dışa aktarım ve geri yükleme için ortak sınır 24 MiB UTF-8 baytıdır. Boyut sınırı aşılırsa mevcut yedek korunur. Dosya ve kayıtlar tek işlemde geri alınır. Önceki v2 SQLite şeması yükseltilir. V2 yedeği dosya ekleri içermediğinden bu yedeği geri almak mevcut defterin yerine yedekteki kayıtları koyar. Yedek kişisel veri içerebilir ve şifreli değildir.

Yerel çatışma deneyinde iki başlığı incele. Yerel başlığı tutabilir veya sentetik uzak başlığı kayıt üzerinde uygulayabilirsin. Seçim SQLite'a yazılır. Yazmadan önce gösterilen yerel başlık tekrar denetlenir. Bu akış uzaktaki bir sistemi değiştirmez veya gerçek senkronizasyon hizmeti işletmez.

## Kanıt sınırı

Otomatik ürün testleri Flutter test motorunda gerçek yerel SQLite çalıştırır. Windows release/kurucu, fiziksel kullanıcı oturumu ve gerçek uzak senkronizasyon ayrıca doğrulanmalıdır.
