# F08_M04 — Bağımsız parti sayımı

[[CALISMA_DUZENI]] uyarınca `exercises/F08_M04` klasörünün tamamını dosya gezgininde `ogrenci/calisma/F08_M04` konumuna kopyala; mevcut çalışmanın üzerine yazma. Yalnız `ogrenci/calisma/F08_M04` içinde düzenle/çalıştır.

## Yönlendirilmiş uygulama

Kopyada IZLEME.md oluştur: [2,null,4] için number/accepted/rejected/total ve tanı adımlarını çiz. Son öğe sonrasında kaynak hata üretirse neden stdout boş kalmalı? Önce bu izi dersin EOF/fatal ayrımıyla doğrula.

## Bağımsız görev

main.dart summarize içini tamamla. Stream<int?> her öğe bir fiziksel kaydın yerine geçen sentetik parti girdisidir; dosya/JSON yok. 1..9 dahil tamsayılar geçerli, null/0/negatif/10+ bozuk. Geçerli öğeler accepted ve total toplamını; bozuklar rejected artırır. İlk iki bozuk öğeye 1 tabanlı `INVALID item=N`+LF; üçüncü bozukta yalnız bir kez `TRUNCATED`+LF; sonrakiler yalnız sayılır. Kaynak EOF olduğunda anahtar sırası accepted,rejected,total olan Map dön. Bütün öğeleri toList ile toplama. Kaynak hatasını catch ile yutma: verilen execute adaptörü FormatException için SOURCE/3, diğer hata INTERNAL/3 verir; fatalde stdout boş, önceki tanılar kalır. EOF temiz0, en az bir bozuk1. Kontrol scriptini veya execute işlevini değiştirerek test geçirme.

Kopyada `dart check.dart` başlangıç RED/exit1, bitince GREEN/exit0 verir. `dart analyze --fatal-infos .` ve `dart format --output=none --set-exit-if-changed .` çalıştır. İki ek test yaz: tam iki bozukta TRUNCATED olmaması ve negatif tamsayının ret edilmesi. Teslim: işlev, ek testler ve IZLEME.md. Çözüm cozumler/F08_M04 altında; bağımsız denemeden açma. Üretim doğrulaması öğrenci başarısı değildir.

## Çözüm gerekçesi

Dar koşul öğeyi doğrular, continue yalnız bozuk öğeyi atlar. await for dışına catch koyulmaz; kaynak hatası çağırana çıkar. Sayaçlar O(1) öğe alanı kullanır. Alternatif tüm tanıları listelemek terminal/bellek sınırını bozar; kaynak hatasını bozuk öğe saymak EOF iddiasını yanlış üretir.
