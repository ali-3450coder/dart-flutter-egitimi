# SQLite repository ve sorgu planı

İlk öğretim: [[F13_M03]]. · İlgili: [[Sema_Migration_ve_Rollback]] ("Şema migration burada öğretilmez" notunun açıkça yönlendirdiği sonraki modül)

Önkoşul: [[F13_M02]].

Repository uygulama modeli ile SQL erişimi arasındaki sınırdır. SELECT satırını typed modele eşler; eksik kaydı null/boş liste/false gibi açık sözleşmeyle döndürür. Bağlantıyı açan kapatır; statement oluşturan finally içinde dispose eder. Parametre bağlamak SQL yapısı ile değeri ayırır; yanlış değer sırasını veya yetkilendirme hatasını çözmez.

EXPLAIN QUERY PLAN sorgunun erişim yolunu gösterir: SCAN tarama, SEARCH seçilmiş aralık erişimidir. Index planı değiştirebilir; sonuç doğruluğu ayrıca test edilir. Ek index yazma ve depolama maliyeti taşır. Plan metni sürüme duyarlıdır; hız/FPS ölçümü değildir. Şema migration burada öğretilmez.
