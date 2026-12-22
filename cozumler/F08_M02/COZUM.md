# Echo-plan referansı — Gerekçe ve kanıt sınırı

Önce öğrenci parser'ını dene. echo.dart bağımsız gramerin referansıdır; main.dart ve check.dart başlangıçtaki uygulama/denetimle aynı kalır.

word/repeat nullable yerelleri “henüz görülmedi” durumunu tutar; repeat'i baştan1 yapıp yalnız değerine bakmak tekrar seçeneği kaçırabilir. Önce canonical1/2/3 metin kontrolü, sonra int.parse yapılır: aksi halde01 ve+1 de sayı olarak geçerdi. Word tek dash olarak kabul edilir; bu araç dosya yolu/stdin yorumlamaz. LF/CR reddi çok satırlı sözcüğün sözleşme dışı çıktısını önler. '--' ile başlayan değer reddi seçenek/değer sınırını korur. Girdi liste elemanları yalnız okunur.

parseEcho IO yapmaz; runEcho kullanım hatası ve help'te perform'u çağırmaz. Başarılı kullanımda repeat kez stdout yazan adaptör çağrılır; stdout'a hata karışmaz. main.dart sınırı domain parser'ından ayrı olduğu için parser denetimi terminale yazmadan yapılır. Ayrı büyük DI framework'üne ihtiyaç yoktur.

Alternatif: token türlerini ayrı nesnelerde tutan ayrıştırıcı veya argüman paketi. Bu iki seçenekli eğitim gramerinde ek kod/bağımlılık maliyeti daha yüksektir. Yeni seçenek türleri ve alt komutlar büyürse bu karar yeniden değerlendirilir; her CLI'ye elle parser yazma kuralı çıkarılmaz.

Gerçek referans kontrolü kökten `dart cozumler/F08_M02/check.dart`; gerçek echo süreci `dart cozumler/F08_M02/main.dart --word çalışma --repeat 2`. Kalite spec'i başarılı referansı, bilerek eksik başlangıcın kontrollü RED/exit1'ini ve gerçek süreç çıktılarını ayrı ayrı kaydeder. Bu üretim sonucu öğrenci ödevini başardı demek değildir.
