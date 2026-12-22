# Referans, GC ve kaynak ömrü

İlk öğretim: [[F07_M02]]. Önkoşul: [[Derleme_Hedefi_ve_Runtime]]. · İlgili: [[FFI_Sahiplik_ve_ABI]] (GC'nin yönetmediği native bellek sahipliği, aynı ömür/sahiplik sorusunun FFI sınırındaki karşılığıdır)

Aliasing iki referansın aynı nesneye ulaşmasıdır. final nesnenin içeriğini değişmez yapmaz. List.of yeni dış liste kurar; iç nesneler varsa sığ kopyada paylaşılabilir. Gereksiz güçlü referansları cache/alan/closure içinde saklamak erişilebilirliği uzatır.

GC erişilemeyen nesnelerin belleğini otomatik geri kazanır; belirli satırda veya belirli zamanda toplama garantisi vermez. Bir referansı null yapmak bütün yolları koparmaz. Finalization callback'inin çalışması bile garanti değildir.

Dış kaynak ömrünü sahibi yönetir: dosya close, abonelik cancel ve sınıfın belgelenmiş dispose sözleşmesi. Asenkron temizlik Future'ını bekle. Bellekteki handle nesnesinin varlığı dosyanın açık olduğunu; nesnenin erişilemez olması dosyanın zamanında kapandığını kanıtlamaz. try/finally normal kontrol akışında temizlik girişimini korur; temizlik hatası/süreç sonlandırması için mutlak başarı garantisi değildir.

Ders kanıtı Windows gerçek dosya kapanışı ve deterministik model mutasyonudur; GC veya finalizer zamanlaması ölçülmez. FFI sahipliği F07_M07 konusudur.
