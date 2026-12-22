# Immutable snapshot ve build deltası
İlk öğretim: [[F12_M08]]. · İlgili: [[Mimari_Karar_Optimistic_Rollback]] (bu modülün kendi metninde doğrudan referans verdiği sonraki ADR modülü)
Snapshot içeriği değişmez; mutable model yeni snapshot referansını yayımlar. Final yalnız referansın yeniden atanmasını sınırlar; mutable koleksiyonu derin dondurmaz.
Watch/Consumer geniş model aboneliği kurar; select/Selector yalnız seçilmiş değerin değişimini filtreler. Model no-op'ı bildirim üretmemesidir; seçilen değerin eşitliği ise bildirimden sonra yalnız belirli bağımlının elenmesidir.
Delta son sayaç eksi baz sayaçtır. Sayaç ek bildirim/setState üretmez. Parent rebuild, provider bildirimi dışındaki bağımsız nedendir. İki panel build sayısı layout/paint/frame süresi veya FPS kanıtı değildir.
Bağlantı: [[Flutter_Provider_Secimi_ve_Scope_Sahipligi]].
