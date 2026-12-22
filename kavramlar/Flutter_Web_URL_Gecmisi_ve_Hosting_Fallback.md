---
tip: kavram
---

# Flutter web URL geçmişi ve hosting fallback

İlk uygulama [[F18_M02]]. · İlgili: [[Web_CORS_CSP_ve_Cerez_Sinirlari]] (hosting/origin kurallarının CORS/CSP güvenlik sınırıyla tamamlanması)

- Hash stratejisinde URL'nin fragment kısmı Flutter'a ulaşır. HTTP sunucusu fragment'ı görmez.
- Path stratejisinde doğrudan açılış ve yenileme URL yoluna belge isteği gönderir. Sunucu uygulama yolları için `index.html` sunar ve tarayıcı adresini korur.
- Router gelen URL'yi ekrana eşler. Uygulama içi gezinme ve tarayıcı geçmişi aynı belgeyle ilerleyebilir.
- Eksik varlık HTTP 404, bilinmeyen uygulama ekranı ise sunucu fallback'inden sonra uygulama hatası olabilir. İkisini Network paneli ve ekrandaki davranışla ayır.
- `base href` derleme varlıklarının göreli yolunu belirler. Alt dizine dağıtımda sunucu kuralıyla aynı kökü kullan.
