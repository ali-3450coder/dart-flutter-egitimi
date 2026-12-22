# F10_M03 — Yönlendirilmiş uygulama çözümü

Başlangıçtaki Alignment.topLeft yerine Alignment.bottomRight seçilir.
Align 240×160 alanı alır; 80×40 çocuğun konumu (240-80,160-40)=(160,120).
Başlık bandı 240-20-20=200 genişliktedir. Rozetin sol üstü
(240-(-20)-60,160-(-20)-60)=(200,120) olur.
Kırpma açılıp kapandığında bu ölçüler değişmez; yalnız dışarıdaki boyama değişir.
Alternatif: aynı yeşil kutu Positioned(right: 0,bottom: 0,width: 80,height: 40)
ile yerleştirilebilir; oranlı hizalama gerekiyorsa Align daha doğrudan niyettir.
Testte beklenen Offset'i (0,0) yapmak hatayı gizler; gereksinimi düzeltmez.
Öğrenci yalnız ogrenci/calisma/F10_M03 kopyasında çalışır.
Bağımsız ödevin çözümü bu dosyada verilmez.
