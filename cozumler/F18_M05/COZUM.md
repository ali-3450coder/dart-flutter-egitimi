# F18_M05 çözümü

Değişiklik [lib/catalog.dart](lib/catalog.dart) içinde, ağ isteğinin hata dalındadır. `read()` ile kayıt okunur. Sonuç `null` ise “Veri yok”, başlık varsa “Saklanan” etiketiyle gösterilir. Dönüş aynı dalda tamamlandığı için yazma işlemi çalışmaz. Ağ başarısında önceki kaydı değiştirmek için `write(fresh)` kullanılır.

Yazma ayrı bir hata alanıdır. Depolama kotası veya erişim engeli olduğunda sunucu başlığı hâlâ kullanılabildiğinden mesaj başlığı korur ve kayıt hatasını ekler. Başka bir yaklaşım önce önbelleği göstermek, isteği ayrıca başlatmaktır. Bu durumda arayüz önceki başlığı hızlı gösterir ancak yenilemenin sürdüğünü ve ekrandaki verinin değişebileceğini belirtmek gerekir.

Bu dizinde `flutter pub get` ve `flutter test` komutlarıyla ağ hatasında kayıtlı başlık, boş kayıt, güncel kayıt ve yazma hatası yollarını doğrula.
