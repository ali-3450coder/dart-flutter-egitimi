# F14_M06 — Sahiplik politikasını düzeltme

Başlangıç mayRead yalnız admin için true döner; normal kullanıcı kendi notunu da okuyamaz. Fail-closed (belirsizlikte reddet) başlangıç veri sızdırmaz, fakat işlev eksiktir. Çözüm `principal.admin || principal.id == owner` koşuludur. Admin yolu korunur; normal kullanıcı yalnız kendi kimliğiyle eşleşen sahibin notunu okur. authenticate, expiry ve revoke kontrolleri kaldırılmaz. İstemciden gelen owner gerçek uygulamada veri kaydının güvenilir sahibiyle karşılaştırılmalıdır; bu fixture yolun son parçasını kayıt sahibinin yerine kullanır ve veri tabanı içermez.

Alternatif her kullanıcıya aynı rol üzerinden tüm notları açmaktır; nesne sahipliği şartını bozduğu için seçilmez. Ayrı izin tablosu paylaşım özellikleri gerektiğinde değerlendirilebilir. Tam kaynaklar bu dizindedir. Bağımsız ödevin kod çözümü burada yoktur.
