# Future toplama timeout ve idempotency

İlk öğretim: [[F06_M04]]. Önkoşul: [[Async_Await_ve_Hata_Sahipligi]]. · İlgili: [[Stream_Olaylari_ve_Abonelik]] (tek seferlik Future toplama modeli, stream'in sürekli olay akışı modeliyle karşıtlık oluşturur)

Future.wait sonuçları girdi sırasıyla verir. eagerError ilk hata teslimini öne alır, diğer işleri iptal etmez. cleanUp hata yolundaki null olmayan başarılı değerleri temizler; başarıda çalışmaz ve throw etmemelidir.

Future.timeout bekleyen yeni sonucu sınırlar, kaynak işlemi durdurmaz. Geç kaynak sonucu seçilmiş yedeği değiştirmez. Retry yeni işlem başlattığından yan etki çoğalabilir. Sonlu girişim sayısı, seçili geçici hata ve backoff politikası gerekir.

Idempotency aynı iş kimliğiyle tekrarın aynı etkiyi korumasıdır. Yanıtın da aynı kalması gerekiyorsa ilk sonuç saklanır. Aynı kimlikle farklı içerik reddedilir. Bellek içi simülasyon, kalıcı atomik kayıt ve dağıtık koordinasyon garantisi sağlamaz.
