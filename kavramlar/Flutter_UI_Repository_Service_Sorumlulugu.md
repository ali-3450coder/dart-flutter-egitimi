# Flutter UI repository service sorumluluğu

İlk öğretim: [[F12_M04]]. · İlgili: [[Dart_Constructor_DI_ve_Test_Doubles]] (bu notun kendi "Bağlantı" alanında doğrudan referans verdiği sonraki modül)

UI sunum ve kullanıcı niyetidir. ViewModel UI snapshot'ını ve bildirimi yönetir. Repository uygulamaya veri sözleşmesi verir, kaynak biçimini doğrular/dönüştürür. Service kaynağa erişir; örnekte gömülü bellek kullanılır, gerçek HTTP/DB kanıtı yoktur. Repository otomatik cache/kalıcılık demek değildir.

Ayrım gerçek değişme nedenlerini sınırlamalıdır. Basit sabit veri için gereksiz katman ekleme; karmaşık ortak kural yoksa domain/use-case zorunlu değildir. Başlangıç hatası kuruşu sadece double'a çevirir; doğru birim dönüşümü repository'dedir, widget'ta yamalanmaz.
