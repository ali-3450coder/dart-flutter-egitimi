# F06_M08 çözüm gerekçesi

main.dart 1..200000 karelerini aynı calculate fonksiyonuyla direct ve Isolate.run yollarında hesaplar:2666686666700000. İki ısınma rapora katılmaz; her yolun yedi ham örneği vardır. Turlarda sıra değiştirilir. Sayaç her örnekte reset/start/stop ile kullanılır; doğrulama, medyan ve çıktı zaman dışında kalır.

Isolate aralığı her seferinde yeni isolate kurulumu, işi, sonuç aktarımı ve await bitişini içerir. İki ısınma her yeni worker'ın JIT'ini eşitleme garantisi vermez. Sürekli worker ve AOT performansı ölçülmez. Sonucun doğru olması zorunlu, isolate'ın hızlı olması zorunlu değildir.

Medyan için kaynak liste kopyalanır, sıralanır ve indeks3 alınır. Yedi örneğin tamamı JSON'da kaldığından tek sayının sakladığı oynaklık görülebilir. Boş/çift örnek sayısı yardımcı fonksiyonun sözleşmesine aykırıdır. Alternatif olarak ortalama raporlanabilir, fakat aynı yöntem ve ham veri açıkça belirtilmelidir; uç süreleri sessizce silmek kabul değildir.
