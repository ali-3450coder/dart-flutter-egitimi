# Stream dönüşümü ve iptal

İlk öğretim: [[F06_M06]]. Önce: [[Stream_Olaylari_ve_Abonelik]]. · İlgili: [[Isolate_Mesajlari_ve_Tasinabilirlik]] (iptal/cancel sözleşmesinin kaynak temizliği, isolate mesajlaşmasındaki port kapatma disipliniyle aynı mantığı paylaşır)

map data türünü dönüştürür; callback throw'u error olayı olur. where data'yı seçer. handleError seçili hatayı sahiplenir, normal dönmesi data üretmez. asyncMap Future sonucunu bekler ve sonraki dönüşüme sırayla geçer; CPU paralelliği sağlamaz.

pause teslimi durdurur, kaynağı her durumda durdurmaz. İç içe pause'lar aynı sayıda resume/sinyal tamamlanması gerektirir. Sinyal hatası stream onError'ına değil sahipsiz asenkron hata yoluna gider. Paused abonelik done'ı alamaz ve controller.close bitişini bekletebilir.

cancel olay alımını bitirir; dönen Future kaynak temizliğinin bitişidir ve hata verebilir. Üretici onCancel, tüketici try/finally ile sorumluluğunu kapatır. await for'dan break erken iptali ve async* üreticisinin finally temizliğini bekler. Sonsuz kaynakta sınırsız tampon çözüm değildir; ayrıntı F06_M09 kapsamıdır.
