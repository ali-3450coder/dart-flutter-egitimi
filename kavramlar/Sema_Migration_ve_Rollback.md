# Şema migration ve rollback

İlk öğretim: [[F13_M04]]. · İlgili: [[Cache_Freshness_ve_Invalidation]] (bu modülün kendi metninde "Önkoşul" olarak referans verdiği sonraki modül); önkoşul [[F13_M03]].

Migration mevcut veriyi koruyarak şema sözleşmesini sürüm adımıyla değiştirir. user_version uygulamanın yönettiği etikettir, SQLite onu kendiliğinden artırmaz. Şema ve sürüm aynı transaction'da değişmelidir; hata durumunda açık ROLLBACK ikisini ve veri dönüşümünü geri alır. user_version şemanın sağlam olduğunun kanıtı değildir.

Tekrar açmada aynı sürüm adımı yeniden uygulanmaz: idempotency aynı etkiyi tekrar tekrar üretmemektir. İleri veya desteklenmeyen kaynak sürümü reddedilir; silip sıfırlamak migration değildir. Açık rollback çalışan süreçteki işlem grubunu iptal eder. Backup/restore geçmiş kopyadan geri yüklemedir; crash recovery ise motorun günlük mekanizmasıyla kesilmiş işlemi toparlamasıdır. Bu üç mekanizma aynı kanıtla doğrulanamaz.
