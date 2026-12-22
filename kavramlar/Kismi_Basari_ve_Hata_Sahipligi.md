# Kısmi başarı ve hata sahipliği

İlk öğretim: [[F08_M04]]. Önkoşul: [[Bounded_JSONL_Akisi]]. · İlgili: [[Async_Await_ve_Hata_Sahipligi]] (hangi katmanın hatayı yorumlayacağı kararı, async/await'in hata sahipliği ilkesinin çok katmanlı CLI'a genişletilmiş hali)

Kısmi başarı, kaynağın sonuna ulaşılmış fakat bazı bağımsız kayıtların reddedilmiş olmasıdır. Kaynak okunamamasıyla aynı değildir: EOF yoksa tam sayım bilinmez. LogScope v1 temiz0, tamamlanmış bozuk1, kullanım2, fatal3 seçer; değerlerin büyüklüğü karar sırası değildir.

Hata sahipliği, hangi katmanın hatayı yorumlayacağı kararıdır. Parser kullanım; tek kaydı çözen dar try JSON/schema; framer limit; strict decoder encoding; süreç adaptörü IO/INTERNAL ve stdout yayınlama sahibidir. Kayıt catch'i çevresine bütün stream'i almak kaynak hatasını yanlışlıkla bozuk kayıt gibi yutabilir.

Tanı bütçesi ile sayaç ayrıdır: ilk20+bir kesilme bildirimi, fakat bütün rejected sayılır. Bu hem gözlemlenebilirlik hem sınırlı çıktı sağlar. EOF öncesinde tanı yazılabilir; rapor yazılmaz. Rapor sabit anahtar/sayı içerir, ham kayıt veya yol taşımaz. [[F08_M01]] sabit v1 ayrıntılarının kaynağıdır.
