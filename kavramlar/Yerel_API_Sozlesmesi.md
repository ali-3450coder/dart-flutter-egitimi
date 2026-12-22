# Yerel API sözleşmesi

İlk öğretim [[F14_M03]]; taşıma [[F14_M01]], DTO [[F14_M02]]. · İlgili: [[Timeout_Iptal_Retry_ve_Cursor]] (sözleşmenin zaman/iptal/yeniden deneme kurallarıyla genişlemesi)

Sözleşme method/path/query/header/body ve response status/header/envelope kurallarının birlikte tanımıdır. Gerçek local socket fixture bu anlaşmayı public ağa bağımlı olmadan test eder; gerçek üretim servisinin davranışını kendiliğinden kanıtlamaz.404 bilinmeyen hedef,405 bilinen hedefte desteklenmeyen yöntemdir; Allow desteklenen yöntemi bildirir.

JSON envelope başarıda data, hatada safe code/path taşır. Client status ve metadata'yı kontrol ettikten sonra envelope içinden DTO üretir. Test-only sürüm başlığı authorization değildir.

HTTP body stream tüketimi kaynak sahipliğidir. Bounded saklama ile sınırsız drain aynı şey değildir: örnek en çok1024byte saklar ama sonlu fixture kalanını discard eder; toplam ağ süresi/bant genişliği güvencesi kurmaz. Async handler future'ları listener callback'inde unutulmaz; teardown pending/failure sahipliğini kapatır. Detaylı kabul tablosu code/F14_M03/CONTRACT.md içindedir.
