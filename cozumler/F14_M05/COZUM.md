# F14_M05 — Yönlendirmeli duplicate düzeltmesi

Başlangıçtaki SequenceGate.accept içinde id<=last true döndürür; tekrar işlenir. Çözüm aynı koşulda false döndürür. last değişmez; yalnız tam last+1 yeni sayılır. Önce aralık kontrolü korunur: negatif veya101değer duplicate diye gizlenmez. Sadece eşit id'yi atmak eski replay id'lerini tekrar yayımlar; bu sözleşmede eski id de atılır. Alternatif her tekrarı hata yapmak mümkündür; replay yapan server ile reconnect'i gereksiz kıracağı için seçilmedi.

Düzeltme yalnız öğrenci kopyasındaki framing.dart dosyasında yapılır. Bu dizindeki kaynaklar tam referanstır. run.dart hem saf bytewise testleri hem native ağ fixture'ını çalıştırır; main'de duplicate assertion'ı düzeltmeden socket testlerine geçilmez. Bağımsız ödevin çözümü burada verilmez.
