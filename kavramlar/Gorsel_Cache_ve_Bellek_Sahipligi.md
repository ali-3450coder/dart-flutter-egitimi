# Görsel cache ve bellek sahipliği

İlk uygulama [[F16_M06]]. · İlgili: [[Platform_Kanali_ve_FFI]] (bellek/dinleyici sahipliği disiplininin platform kanalı temizliğinde karşılığı)

Sıkıştırılmış dosya boyutu, çözülen piksel boyutu, `ImageCache.currentSizeBytes` ve süreç belleği farklı ölçümlerdir. `ResizeImage` daha küçük çözümleme boyutu isteyebilir. Farklı ayar farklı cache anahtarı olabilir.

`keepAlive` tekrar kullanım girdisini, `live` dinleyici yaşam döngüsü takibini gösterir. Kullanım bittiğinde aynı akıştan aynı dinleyiciyi kaldır. Tekrarlı yükle ve bırak akışında canlı sayacı gözle. PSS'yi süreç düzeyinde ayrı değerlendir.
