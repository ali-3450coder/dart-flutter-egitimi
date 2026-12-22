# Dosya, anahtar-değer ve veritabanı
İlk öğretim: [[F13_M01]]. · İlgili: [[SQL_Iliski_Kisit_Transaction]] (anahtar-değer/dosya sınırından ilişkisel veritabanı kısıtlarına geçişin doğrudan sonraki adımı)

Bellek nesnesi süreç ömründedir. Yeni nesneyle okuma süreç yeniden başlatma kanıtı değildir; ayrı yazıcı kapanıp ayrı okuyucu açılmalıdır.
Dosya byte/metin saklar; biçim ve sorgulama uygulamaya aittir. Preferences küçük basit anahtar-değer ayarlarına uygundur; güvenli kasa veya ilişkisel veri deposu değildir. Veritabanı sorgu/kısıt/transaction gereksinimleri için değerlendirilir; DB de fiziksel dosya kullanabilir.
Temp fixture gerçek I/O sınar fakat sistem temizleyebilir; uygulama belge dizini/cihaz kalıcılığı kanıtı değildir. [[Mimari_Karar_Optimistic_Rollback]].
