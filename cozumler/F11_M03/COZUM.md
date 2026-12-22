# F11_M03 küçük uygulama çözümü

Önce [[F11_M03]] öğrenci kopyasında abc kodunun neden yanlış kabul edildiğini gözle.
Bu paket yalnız küçük uygulama çözümüdür; bağımsız Kütüphane teslim görevi çözümü değildir.
validateAccessCode boşluk kontrolünden sonra tam LAB- ve üç ASCII rakam desenini denetler;
eşleşmiyorsa düzeltme mesajı, eşleşiyorsa null döner. RegExp başlangıç/son sınırları fazla metni reddeder.
Bu validator metni değiştirmez, odak veya ağ işi yapmaz. Hatalı alana odak submitForm içindedir.
Başlangıç aynı testte RED; bu ayrı çözüm GREEN bekler. Çalışma dizini cozumler/F11_M03:
flutter pub get --offline, flutter test --no-pub. İstemci biçim kabulü gerçek kayıt başarısı değildir.
