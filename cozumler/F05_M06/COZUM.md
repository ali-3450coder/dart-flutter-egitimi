# F05_M06 çözümleri

practice.dart: openSync başarılı olduktan sonra kullanma try'a, closeSync finally'ye alınır. Hata kullanımda üretilir; finally önce Kapatıldı, dış catch sonra Kullanma reddedildi yazar. Açma başarısızsa iç try'a girilmez. Bu küçük çözümde close hatası enjekte edilmez; çift hata politikası ders E02'dedir. Root yalnız bu main'in createTempSync sonucudur.

main.dart: E01/E02'yi göreli import ile yeniden kullanır. Yeni root ve ESKİ içeriği hazırlanır. Fault.write ilk gerçek byte sonrası kontrollü hata, Fault.commit rename öncesi kontrollü hata, Fault.none normal koşumdur. Her for turunda yeni events listesi vardır. FileSystemException catch'i hata raporlar; hedef okuması ve staging existsSync çağrısı son durumu gösterir. fault.name enum değerinin kısa adını verir. İlk iki tur ESKİ/false, son tur Yeni İ😀/false üretir. En dış removeLab sadece bu koşumun özel kökünü siler.

Ek bozuk-girdi denemesinde fixture ESKİ olarak sıfırlanır; saveNote boş metni reddeder ve Ret: girdi / ESKİ / Staging kaldı: false gözlenir; üretim risk testi yeni hedefte hiç dosya oluşmamasını ve mevcut hedefte byte korunmasını ayrıca sınar. Çözüm, öğrencinin ödevi yaptığına dair kanıt değildir. Gerçek rename arızasının her koşulda rollback garantisi yoktur; enjeksiyonlar OS disk/flush/close arızası değildir.
