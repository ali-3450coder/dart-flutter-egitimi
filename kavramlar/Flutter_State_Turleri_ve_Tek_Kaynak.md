# Flutter state türleri ve tek kaynak

İlk öğretim: [[F12_M01]]. · İlgili: [[Flutter_Listenable_Bildirim_ve_Omur]] (bu notun "Önceki" olarak doğrudan referans verdiği sonraki modül)

Local/app state paylaşım kapsamını, ephemeral/persisted ayrımı ömür ve saklama ihtiyacını sorgulamak için kullanılır. Flutter belgelerinde ephemeral ve local terimleri çoğunlukla aynı UI kategorisini anlatır; bu ders kapsam ile saklama kararını ayrıca değerlendirir. Ortak veri olmak diske kaydedildiğini göstermez.

Ownership, değeri oluşturma/değiştirme/sonlandırma sorumluluğudur. Sahip bütün tüketicileri kapsayan en yakın uygun üsttedir. Veri aşağı, değişiklik niyeti callback ile yukarı taşınır. Tek kaynak bir olgu için tek yetkili değerdir; türetilen adet ayrıca tutulmaz. Her şeyi tek global nesnede toplamak bu ilkenin şartı değildir.

Detay açıklamasının geçici görünürlüğü child State'indedir. Parent favorisi detayın kaldırılmasını aşar; kök yeniden kurulumunu aşmaz. Kalıcı depolama örnekte uygulanmaz.
