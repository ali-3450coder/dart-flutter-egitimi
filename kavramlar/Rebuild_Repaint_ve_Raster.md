# Rebuild, repaint ve raster

İlk uygulama [[F16_M05]]. · İlgili: [[Gorsel_Cache_ve_Bellek_Sahipligi]] (raster çıktısının bellek/cache sahipliği sınırıyla devamı)

Rebuild widget açıklamasını kurar. Repaint çizim komutlarını tekrar kaydeder. Raster, engine'in çizim komutlarını görüntüye dönüştürdüğü aşamadır.

`CustomPainter(repaint: listenable)` çizim bildirimi için her adımda widget kurulumu gerektirmez. `RepaintBoundary` hareketli çizim ile komşu sabit içeriği ayrı boyama katmanlarına alabilir. Sayaçların azalması gözlenen alt ağacın daha az iş yaptığını gösterir. Kare raster süresi bütün kareye aittir ve profil kaydından ayrıca okunur.
