# State ve yaşam döngüsü
İlk öğretim [[F09_M06]]. · İlgili: [[Flutter_Gecici_Yuzeyler_Async]] (mounted kontrolünün async dialog/sheet sonrası uygulamadaki somut hali)

StatefulWidget değişmez yapılandırma; State o ağaç
kullanımının değişebilir verisidir. createState sonrası initState tek kurulum,
didChangeDependencies ortam bağımlılığı, didUpdateWidget uyumlu yeni config,
build yan etkisiz UI tanımıdır. deactivate geçici ayrılma olabilir; dispose kalıcı
sondur. setState callback'i senkron olmalı. mounted kontrolü await sonrası artık
bağlı olmayan State'e sonucu uygulamayı engeller; işi iptal etmez. Bare Future'ın
cancel metodu yoktur. İptal edilebilir kaynak varsa gerçek abonelik/iş dispose'da
sonlandırılır; bu kontrollü Future örneğinde tamamlanma yalnız yok sayılır.
