# Telemetride veri azaltma

[[F21_M06]] · [[Tehdit_Modeli_ve_Guven_Siniri]] · İlgili: [[F24_M08_Yerel_Entegrasyon_ve_Gozlenebilirlik]] (gözlenebilirlik kaydının hangi alanları taşıyacağının aynı veri azaltma ilkesiyle sınırlanması)

Olay kaydı yalnız tanımlanan amaca gerekli verileri taşımalı. Alan ve değer izin listeleri, ham giriş yerine küçük ve sabit bir kayıt biçimi üretir. Bir serbest metni korumadan önce hangi verinin gerekli olduğunu belirlemek, sonradan maskelenmesi gereken veri miktarını azaltır.

Kayıt erişimi ve saklama süresi ayrı kontrollerdir. Uygulama kaydı dışında hata izleme ve ağ altyapısındaki kayıtlara da aynı sınırlar uygulanmalıdır.
