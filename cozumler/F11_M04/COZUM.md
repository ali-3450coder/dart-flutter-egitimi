# F11_M04 küçük uygulama çözümü

Önce [[F11_M04]] öğrenci kopyasında özet1 iken editör0 kalmasını gözle.
Bu paket yalnız küçük uygulama çözümüdür; bağımsız Çalışma oturumu görevi çözümü değildir.
Editör metni copiedQuantity yerine widget.quantity okur; gereksiz copiedQuantity alanı ve onu
başlatan initState kaldırılır. detailsOpen yalnız yerel görünümü ilgilendirdiğinden child'da kalır.
Ortak quantity parent'tadır; callback isteği parent guard'ından geçip iki kardeşe yeniden verilir.
didUpdateWidget ile kopyayı eşitlemek bu örnekte fazladan kaynak ve senkronizasyon yükü bırakır.
Başlangıç aynı testte RED; bu ayrı çözüm GREEN bekler. Çalışma dizini cozumler/F11_M04:
flutter pub get --offline, flutter test --no-pub. Gizle/göster ve parent reset yollarını da doğrula.
