# SQL ilişki, kısıt ve transaction
İlk öğretim: [[F13_M02]]. · İlgili: [[SQLite_Repository_ve_Sorgu_Plani]] (bu modülün kendi metninde "Önkoşul" olarak referans verdiği sonraki modül)

Tablo satırları kayıttır; PRIMARY KEY kimlik, FOREIGN KEY ilişkiyi korur. UNIQUE tekrar, NOT NULL eksik değer, CHECK koşul denetimidir. Null SQL'de bilinmeyen değerdir; CHECK tek başına NOT NULL yerine geçmez.
Parametreli sorguda SQL yapısı ve değer ayrı bağlanır. BEGIN/COMMIT grup onayı, ROLLBACK grup geri almadır; varsayılan constraint statement hatası önceki statement'ı otomatik geri almış sayılmaz.
SQLite foreign_keys her bağlantıda transaction öncesi etkinleştirilir. Ayrı normal bağlantı commit edilmemiş yazıyı görmez; WAL/lock/thread güvenliği bu basit kanıttan çıkarılmaz. [[Depolama_Dosya_Anahtar_Deger_Veritabani]].
