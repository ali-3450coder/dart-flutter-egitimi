# Cache, ETag ve offline

İlk öğretim [[F14_M09]]. · İlgili: [[Test_Katmanlari_ve_Kanit_Siniri]] (ağ/cache davranışının hangi test katmanında kanıtlanabileceği sınırı)

Cache yeniden edinilebilir veri kopyasıdır; persistence süreçler arasında saklamadır. Biri diğerini zorunlu kılmaz. Freshness belirli süre yeniden sormadan kullanım; revalidation değişip değişmediğini servera sormaktır. ETag opaque temsil doğrulayıcısı; If-None-Match bunu geri gönderir. 304 gövdesizdir, eldeki doğru kaydın body/veri alanı yeniden kullanılır; cache miss ile 304 hata olmalıdır.

no-cache saklama yasağı değildir: yeniden kullanmadan başarılı doğrulama gerekir. no-store saklanmamasını ister; zaten ayrı bellekte duran her şeyi sihirli silmez. Kullanıcıya özel cache key ve logout/session switch invalidation gerekir. In-flight response yeni oturuma eski veriyi yazmamalıdır.401/403 auth hatası network kesintisiyle karıştırılmaz; 500 için stale ayrı politika kararıdır, bu ders reddeder.

Offline fallback açık stale etiketi ve yaş sınırı gerektirir; no-cache/no-store kuralı gevşetilmez. Native server kapanışı cihaz uçak modu/UI kanıtı değildir. CORS yalnız browserın cross-origin response erişim politikasına aittir; server authn/authz yerine geçmez. [[F14_M06]], [[F14_M07]], [[F14_M08]] ve [[F13_M07]] güven sınırlarına bağlanır.
