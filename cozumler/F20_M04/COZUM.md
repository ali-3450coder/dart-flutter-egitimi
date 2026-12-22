# F20_M04 — Çözüm

Cihazı Xcode'daki hedefle eşleştir ve geliştirme profilinin o cihazı kapsadığını kontrol et. Cihazın eşleşmesi, doğru imza ve Developer Mode ayrı önkoşullardır. Eksik capability için Runner hedefinin Signing & Capabilities tablosunu ve profilin izin verdiği yetkileri birlikte denetle. Doğru profil ve yeniden imzalanmış artefaktla cihaz denemesini tekrarla.

Onaylı taslağı uygulama soğuk açılışta yerel depodan geri okumalıdır. Sonraki düzenleme onaylanmadan süreç sonlanırsa önceki kayıt görünür. Yalnız foreground→background olayında yazma, olay atlanınca veri kaybı yaratır.

Bağımsız görevde Simulator debug ile ilk açılış ve dönüşü ölç. Cihaz geliştirme koşumunda sürüm, imza koşulu ve taslak geri yüklemeyi kaydet. Dağıtım sürümü gerekiyorsa TestFlight veya mağaza akışını ayrı koş. Otomatik imza Xcode'un ayar yönetimini kolaylaştırır. Profil denetimi kaynak, yetki ve hedef uyuşmazlığını tanılamakta kullanılabilir.
