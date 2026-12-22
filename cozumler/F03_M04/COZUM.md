# F03_M04 — Çözüm gerekçesi

Önce [[F03_M04]] ödevini kendi kopyanda dene. unitPrice zorunlu, quantity ve discount sondaki isteğe bağlı konumsal gruptadır. Yalnız discount vermek istiyorsan quantity yerini de doldur: totalPrice(20, 1, 5). totalPrice(20, 5) indirim değil beş adet demektir.

İlk if || ile üç geçersizlik koşulunu birleştirir. -1 geçersiz girdi işaretidir; geçerli sonuç negatif olamaz. Sonuç negatif hesaplanırsa ikinci if 0 döndürür; indirimin ücreti eksiye düşürmesine izin verilmez. Alternatif tasarımda named quantity/discount sıralama hatasını azaltır. Burada amaç isteğe bağlı konumsal sözleşmenin sınırını anlamaktır.
