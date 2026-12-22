# F09_M03 çözüm gerekçesi
Küçük uygulama: main içindeki message değerini testin beklediği Merhaba Öğrenci yap.
Widget alanına sonradan atama eklenmez; final yapılandırma constructor ile alınır.
Bağımsız görev için aynı GreetingApp sınıfına final String title eklenir;
constructor this.title = boş String varsayılanını alır ve MaterialApp title: title kullanır.
main iki girdiyi de sağlar. title işletim sistemi/pencere başlığı bilgisidir;
ekranda Text olarak otomatik görünmez. Alternatif sabit başlık, yeniden kullanım
beklenmiyorsa daha az API gerektirir. Bu görev yapılandırma aktarımını denetler.
