# Saf fonksiyonlar ve yan etkiler

İlk tam öğretim: [[F03_M09]]. · İlgili: [[Scope_Closure_ve_Tearoff]] (closure'ın yakaladığı durum, saflık/yan etki tartışmasının temel örneğidir)

## 5. Arka planda ne oldu?

Saflık bir fonksiyon adı veya final sayısı değil, veri akışı sözleşmesidir. Closure yalnız değişmez bir yapılandırma değeri okuyorsa saf olabilir; önceki çağrıdan kalan sayacı değiştiriyorsa durum taşır. Parametre olarak zaman/ayar değeri vermek gizli bağımlılığı açık yapar; o değeri üreten IO sınırının etkisini yok etmez. Bir değişebilir listeyi değiştirmeden okumak aynı değerli girdiler için tutarlı olabilir; çağrılar arasında liste değişirse girdi değerleri de değişmiştir.

Küçük deterministik çekirdeği sınamak kolaydır: giriş ver, sonucu karşılaştır, girdinin korunduğunu kontrol et. İki çağrının eşit çıkması tek başına yeterli değildir (E02). Liste == genel içerik eşitliği değildir; testte uzunluk ve öğeleri karşılaştır. Record eşitliği karşılık gelen alanların == işlemini kullanır; içinde liste varsa derin liste eşitliği eklenmez.

[[MOC_Dart]]
