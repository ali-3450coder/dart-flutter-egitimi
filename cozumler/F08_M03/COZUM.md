# Ayrı stok stream referansı

Çözümün _lines işlevi belleği sınırlı bir satır buffer'ı tutar; LF gelince listeyi devreder ve yeni liste oluşturur. Eski liste clear edilmediği için downstream'in tuttuğu olay sonradan değişmez. Bu ödev LF-only olduğu için pendingCR yok; CRLF'yi otomatik normalleştirmek sözleşmeyi ihlal eder. Kaynak byte parçaları hangi boyutta gelirse gelsin128byte kontrolü add'den öncedir;4096dosya/100satır sınırı her byte'ta kontrol edilir.

Schema JSON parse'dan ayrıdır: iki doğru anahtar, doğru tür ve scalar/units aralığı birlikte aranır. accepted doğrulamadan sonra, matched/total filtre içinde artırılır. Filtre dışı geçerli kayıt reddedilmez. BOM decode'dan önce aranır çünkü utf8.decode prefix BOM'u atabilir. Runes surrogate çiftini birleştirir ama eşsiz surrogate'ı tek başına bırakır; aralık kontrolü bu yüzden zorunludur.

Alternatif utf8.decoder+LineSplitter kısa görünür; bu ödevde LF-only, prefix BOM yasağı ve bounded rawbyte satır limiti ayrıca korunmadıkça eşdeğer değildir. Tüm source.toList kullanmak ilk olay için EOF bekler ve toplam belleği girdiye bağlar. Referans böyle bir toplama yapmaz; testte hazırlanan küçük byte listeleri üretim algoritması değildir.

Gerçek komut `dart cozumler/F08_M03/check.dart`: GREEN/exit0; sabit başlangıç aynı denetimde RED/exit1. Genel format/analysis spec'e dahildir. Öğrenci kendi çözümü için test kanıtı üretir; referans çıktısını kendi başarısı olarak sunmaz.
