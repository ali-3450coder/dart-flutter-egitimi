# Flutter state sahibi ve lifting

İlk öğretim: [[F11_M04]]. · İlgili: [[Flutter_State_Turleri_ve_Tek_Kaynak]] (sahiplik/lifting ilkesinin app-state tek kaynak ilkesine genişlemesi)

Paylaşılan veri onu tüketenlerin en yakın ortak sahibinde tutulur.
Veri constructor parametresiyle aşağı, değişim isteği callback ile yukarı gider. Child prop'u
initState'te kopyalayıp gösterirse sonraki güncellemeyi kaçırabilir; bağımsız taslak gerekmiyorsa
güncel widget prop'unu oku. Yalnız bir görünümü ilgilendiren geçici bool yerelde kalabilir.
setState senkron mutasyonu yapıp bu State için build planlar; async callback kabul edilmez.
Build'de iş eylemi yapma. Türetilen toplamı ayrı mutable kaynak yapma. Parent rebuild'i child
State'ini zorunlu sıfırlamaz; child unmount/remount yerel State'i yeniden yaratır. Kalıcılık farklıdır.
