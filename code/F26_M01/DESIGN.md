# Sentinel Desk P3 ilk kararlar

## Gereksinim ve servis sözleşmesi

- R1. Yalnız yetkilendirilmiş içe aktarım kanalındaki sentetik LogScope kayıtlarını yerel depoya al. Geçersiz kaydın güvenli hata kodunu üret.
- R2. Okuyucu olayları kaynağa, zamana ve seviyeye göre bulur. Açık olay özetinde kimlik, kaynak ve seviye bulunur.
- R3. Yerel sahte AI seçili olay için açıklama ve mevcut olay kimliklerinden kaynak verir. Açıklama kullanıcı onayı veya sistem eylemi üretmez.
- R4. Farklı roller, hassas alan maskeleme, kesilen akış ve yeniden deneme ayrı sınanır.

Planlanan ilk okuma `GET /events/{id}`. Başarı gövdesi id, source ve level taşır. Kimlik 1–40 kod birimi içinde ve boşluklardan ibaret olmamalı. Kaynak service veya worker, seviye info veya warning olmalı. Dış yanıtta ayrıntı veya ham kayıt yer almaz. Sonraki uygulamada eksik oturum 401, yetkisiz kaynak 403, bulunamayan kimlik 404 olmalı. Bu modül yalnız aynı süreçte veri doğrulayıcıyı çalıştırır.

## Tehdit modeli

| Varlık ve sınır | Risk | Denetim ve kanıt |
|---|---|---|
| Dosya → içe aktarım | Bozuk veri ve aşırı büyük girdi | Ayrıştırma reddi, tip/boyut sınırı ve kısmi yazma denetimi |
| Depo → API | Başka kullanıcıya ait kayıt veya iç ayrıntı sızıntısı | Nesne yetkisi ve dış alan seçimi |
| Kayıt → AI açıklaması | Kaynakla desteklenmeyen iddia veya uygunsuz veri aktarımı | Kaynak kimliği doğrulaması, minimizasyon ve insan incelemesi |
| Uygulama → tanı kayıtları | Hassas veri kaydı | Sabit biçim ve sentetik vaka kimliği |

## ADR 001

Referans ürünün ilk sınırı salt okunur olay özetidir. Ham veri ve dış görünüm ayrı tutulur. Ekranın doğrudan ham kaydı okuması kodu kısaltabilir, ancak paylaşılabilir alanları ayrı yönetmeyi zorlaştırır. Bu modülde ağ, veri tabanı ve model servisi açılmaz. Sonraki modüller ayrı ve sabit kaynak görüntüleri ekler.
