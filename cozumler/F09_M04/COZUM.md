# F09_M04 çözüm gerekçesi
Küçük uygulamadaki hata SizeCard.width yerine SizedBox'a sabit 80 verilmesidir.
Düzeltme width named girdisine mevcut width alanını aktarmaktır. Widget nesnesini
mutasyona uğratmak veya yeni key üretmek gerekmez; aynı konum/tip korunur.
Bağımsız görev: SizeCard'a final double height alanı, constructor'a this.height = 40
varsayılanı eklenir; SizedBox.height bu alandan alınır. TreeApp kendi height alanını
aynı varsayılanla alıp SizeCard'a iletir. Böylece mevcut test çağrıları geçerlidir.
main'de width 120 ve height 60 verilebilir. Varsayılan seçmek geriye uyumluluğu
korur; required seçilse bütün çağıranların güncellenmesi gerekirdi.
