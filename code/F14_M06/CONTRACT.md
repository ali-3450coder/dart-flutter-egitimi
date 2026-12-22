# F14_M06 — Yerel oturum sözleşmesi

Yalnız native loopback HTTP, paket yok. Principal sunucu fixture'ının doğrulanmış kabul ettiği kimliktir; establish istemciye açık login endpoint değildir. Tahmin edilebilir opaque tokenlar yalnız test etiketidir. Access10, family/refresh100 sanal saniye; now>=expires reddedilir. Refresh rotasyonu family mutlak süresini uzatmaz. Eski access süresi dolana kadar geçerlidir; replay veya logout family'yi tümden iptal eder. Replay denetimi için tüketilmiş refresh kaydı korunur; sınırsız sunucu tasarımı değildir.

GET /notes/{owner}: eksik/bozuk/bilinmeyen/expired/revoked access401; eksikte Bearer challenge, diğerlerinde invalid_token. Sahip veya admin200 UTF8; başka sahibin kaydı403. POST /logout: geçerli access204 ve family revoke. POST /refresh: Authorization başlığında refresh, başarılı200 ve iki satırlık access/refresh gövdesi; başarısız401. Refresh endpoint'i öğretim amaçlı özel sözleşmedir, OAuth token endpoint'i değildir. Yanlış method/path404. Token query'den okunmaz, hiçbir token loglanmaz. Response Cache-Control:no-store.

Tek isolate içindeki rotate await içermez; lookup/used/update/issue araya başka event callback girmeden çalışır. Çok süreç/DB atomikliği kanıtı değildir. Aynı refresh iki kez gelirse ikinci kullanım replay sayılır, ilk isteğin yeni çifti de iptal olur. Client yenilemeyi tek aktif iş halinde birleştirmelidir; ağ yanıtı kaybı/yeniden deneme için üretim politikası ayrıca gerekir. Bilinmeyen rastgele token herhangi bir family'yi iptal edemez.

Kanıt dışı: TLS, şifre/kimlik sağlayıcı, rastgele token üretimi, hashli kalıcı store, çok cihaz, dağıtık yarış, gerçek mobil/web UI, saldırı dayanımı. F13 cihaz ürün kapısı açık kalır.
