# F10_M04 — Yönlendirilmiş uygulama çözümü

InsetTile dış Padding all0 yerine all8 olmalıdır. İç16 ve içerik80×40 için
mavi gövde112×72, gri dış alan128×88 olur. İç24 için gövde128×88, dış144×104.
Child80×40 kalır. Container margin8/padding16 aynı toplamı üretir; margin kendi
başına gri boyamaz, dış ColoredBox griyi görünür kılar.
Alternatif dış boşluk Container.margin ile kurulabilir. Küçük bileşim her kutunun
sorumluluğunu görünür kıldığı için geometriyi test etmek daha açıktır; performans
üstünlüğü iddia edilmez. Testte dış ölçüyü küçültmek hatayı gizler.
Yalnız ogrenci/calisma/F10_M04 kopyasında çalış. Bağımsız ödev çözümü verilmez.
