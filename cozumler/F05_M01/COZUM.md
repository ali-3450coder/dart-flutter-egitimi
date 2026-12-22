# F05_M01 — Ayrı gerekçeli çözüm

Önce öğrenci kopyasında çalış; çözümü başlangıca taşıma. readScore küçük uygulamanın çözümüdür: tryParse null döndürdüğünde 0 uydurmak yerine FormatException atar; geçerli 0 korunur. Kopyandaki main ile sınanır.

main bağımsız ödevin placeOrder akışını çalıştırır. Metin ayrıştırma başarısızlığı FormatException; ticketTotal API'sinin negatif sayıyla çağrılması ArgumentError.value olur. Sıfır geçerlidir; toplam sıfırdır. throw normal dönüş üretmez; hata halinde başarı satırı çalışmaz. Negatif girdiyi ticketTotal içinde kontrol etmek doğrudan fonksiyon çağrılarını da korur. Alternatif: kullanıcı sınırında negatif sayıyı ayrı iş kuralı hatasıyla reddetmek; bu ödevde negatif saymayan API sözleşmesi özellikle görünür tutulmuştur. Sadece assert kullanmak çalışma kipine bağlıdır ve bu sözleşmenin yerine geçmez.

Kökten dart cozumler/F05_M01/main.dart 2 -> Tutar: 30 / Sipariş tamamlandı; 0 -> Tutar: 0 / Sipariş tamamlandı; x -> FormatException, -1 -> ArgumentError, ikisinde başarı satırı yok. Sınır koşumlarını `python -X utf8 -B code/F05_M01/verify.py behavior` ile gör.
