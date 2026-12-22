# JSON → DTO → domain sınırı

İlk öğretim: [[F14_M02]]. Temel JSON: [[F05_M05]]; taşıma/HTTP: [[F14_M01]]. · İlgili: [[Urun_Logu_Allowlist_Redaction_ve_Observability]] (alan bazlı allowlist/doğrulama disiplininin log şemasında tekrarı)

JSON decode sözdizimini nesne ağacına çevirir; alan sözleşmesini doğrulamaz. DTO (Data Transfer Object) dış servisin sözleşmesini temsil eder. Bu dersteki DTO üretim yöntemi required/missing/null/type/range ve unknown key politikasını doğrular; domain dönüşümü kabul edilmiş alanları normalize eder. Immutable domain hem final alan hem dış mutable koleksiyonla bağı koparan değiştirilemez kopya gerektirir.

Missing ile null aynı değildir: containsKey varlığı, indeksle okuma değeri gösterir. int kimlikte 1.0 reddedilir; num fiyat int/double kabul eder; sonlu aralık kontrolünden sonra sayısal temsil dönüştürülmeden korunur. Gerçek para hesabında binary floating point sözleşmesi ayrıca değerlendirilmelidir.

Sabit property path+error code tanısı, raw body veya parser'ın kaynak içerebilen FormatException metninden daha güvenlidir. İlk hata yeterlidir; sınırsız tanı toplama yok. String uzunluk sınırı decode öncesi ağ byte/stream sınırının yerine geçmez. Duplicate JSON key ve genel şema standardı iddiası kurulmaz.
