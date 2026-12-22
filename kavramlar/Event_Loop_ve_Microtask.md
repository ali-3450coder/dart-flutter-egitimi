# Event loop ve microtask

İlk öğretim: [[F06_M01]]. · İlgili: [[Future_Zinciri_ve_Tamamlama]] (microtask sırası, Future then zincirinin hangi noktada çalıştığını belirleyen temel kuraldır)

Event loop hazır olay callback'lerini birer birer yürütür. Mevcut senkron gövde bittiğinde microtask kuyruğu boşalana kadar işlenir; sonra sonraki olay alınır. Olay içinden eklenen microtask de sonraki olaydan önce çalışır.

scheduleMicrotask parametresiz callback'i microtask kuyruğuna kaydeder. Timer.run parametresiz callback'i sıfır süreli Timer olarak zamanlar; hemen çağırmaz. Kaydetmek tamamlanmak değildir. Callback closure ile dış değişkeni çalıştığı anda okuyabilir.

Microtask senkron gövdeyi kesmez ve CPU işini paralelleştirmez. Kendisini sınırsız yeniden kaydeden zincir olayları aç bırakabilir. F06_M01 örneği üç adım sınırıyla bu önceliği güvenli gösterir. Bağımsız I/O tamamlanma sıraları için genel garanti çıkarma.
