# F16_M02 yönlendirmeli uygulama çözümü

`lib/main.dart` çizim ve isabet için aynı `center` ve `radius` sabitlerini kullanır. `position - center` vektörünün kareli uzunluğu en çok yarıçapın karesiyse isabet kabul edilir. Eşitlik daire sınırını dahil eder. Başlangıçta x ve y ayrı sınırlandığı için `(170, 170)` yanlışlıkla isabet sayılır.

Çözüm dizininde `flutter pub get --offline` ve `flutter test --no-pub --reporter=expanded` çalıştır. Kenar, merkezde aç/kapa ve köşede ıska davranışlarını ayrı ayrı incele. Karmaşık bir çizimde ortak bir `Path` ve `Path.contains` kullanmak görünür şekille etkileşim sınırını birlikte koruyabilir. Bu basit dairede kareli mesafe hesabı bölgeyi doğrudan ifade eder.

Bağımsız ödevi kendi [[CALISMA_DUZENI|çalışma kopyanda]] yap.
