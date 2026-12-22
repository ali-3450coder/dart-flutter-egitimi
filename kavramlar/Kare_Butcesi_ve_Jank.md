# Kare bütçesi ve jank

İlk uygulama [[F16_M04]]. · İlgili: [[Rebuild_Repaint_ve_Raster]] (kare süresinin rebuild/repaint/raster aşamalarına ayrıştırılması)

Referans kare aralığı `1000 / Hz` milisaniyedir. `FrameTiming.buildDuration` UI işini, `rasterDuration` çizim işini ve `totalSpan` vsync ile raster sonu arasındaki gecikmeyi gösterir.

UI ve raster aşamaları ardışık kareler arasında örtüşebilir. Toplam gecikmenin eşiği aşması, kendi başına düşen kare sayısı vermez. Darboğazı profile kipinde aynı iş akışını tekrar ederek ve zaman çizelgesindeki uzun işi bularak araştır.
