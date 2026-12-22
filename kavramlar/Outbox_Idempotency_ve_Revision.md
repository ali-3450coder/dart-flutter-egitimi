# Outbox, idempotency ve revision
İlk öğretim: [[F13_M06]]. · İlgili: [[Secure_Storage_ve_Anahtar_Siniri]] (aynı fazın güvenilirlik ekseninde senkron bütünlükten anahtar/kasa bütünlüğüne geçiş)

Outbox yerel veriyle aynı transaction'da saklanan gönderim niyetidir. Retry aynı operationId ve payload ile olur; alıcının etki ve receipt'i aynı transaction'da saklaması duplicate teslimi ek etkiden ayırır. ACK kaybı başarı bilinmiyor demektir; başarısızlık kesinleşti demek değildir. Revision koşulu başkasının güncellemesini sessiz ezmeyi önler. Conflict taslağı korur ve açık ürün kararı ister. Örneğin tek-worker/tek-pending sınırı çok worker garantisine genişletilemez. [[Cache_Freshness_ve_Invalidation]] salt okuma cache politikasıdır; outbox değildir.
