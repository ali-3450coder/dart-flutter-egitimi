# Çözüm gerekçesi

Küçük uygulamada count, restoreState içinde kaydedilir; constructor oluşturmak tek başına serileştirme sağlamaz. setRestoredRoutePath seçimsiz / için configuration, açık/geçersiz URL için fromUrl kullanır.

Bağımsız görevde parser yalnız /lesson/3 yolunu kabul eder; katalog üçüncü düğmeyi üretir. lesson-3 sayfa anahtarı ve restorationId, önceki dersin counter bucket’ını ayırır. assignment_test.dart önce ders1 sayacını1 yapar; açık URL3 ile restart sonrası ders3/sayaç0, nötr URL ile ikinci restart sonrası ders3/sayaç1 bekler.

Alternatif: rota bilgisini ayrı RestorableInt içinde saklamak mümkündür; Router zaten kendi configuration bilgisini kaydettiğinden burada ikinci route kaydı gereksiz iki doğruluk kaynağı oluşturur. Sayaç uygulama veritabanı değildir; kalıcı öğrenme kaydı için farklı depolama gerekir.
