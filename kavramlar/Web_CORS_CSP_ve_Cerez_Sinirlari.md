---
tip: kavram
---

# Web CORS, CSP ve çerez sınırları

İlk uygulama [[F18_M03]]. · İlgili: [[Istemci_Sirlari_ve_Backend_Proxy]] (tarayıcı kaynak/çerez sınırının istemci sırrı taşıyamama ilkesiyle örtüşmesi)

- Origin şema, ana makine ve port üçlüsüdür. Site hesabı portu kullanmaz.
- CORS, API yanıtının farklı origin'deki tarayıcı koduyla paylaşılmasını yönetir. HTTP isteği API'ye ulaşmış olabilir.
- CSP, belge kodunun bağlanabileceği kaynakları `connect-src` ile sınırlar. Engellenen bağlantının hedefi istek almaz.
- Fetch'in `credentials` kipi ile çerez nitelikleri birlikte değerlendirilir. `HttpOnly` JS okumasını, `SameSite` site bağlamını, `Secure` bağlantı güvenliğini, `Path` yol kapsamını belirler.
- Sunucu tarafındaki kimlik doğrulama ve yetkilendirme ayrı kontrollerdir.
