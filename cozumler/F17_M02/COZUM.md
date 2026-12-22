# F17_M02 — İzin yolunu doğrula

Küçük uygulamada `settings` durumunun eylemi `settings` komutudur. Flutter düğmesi bu komutla Android'in uygulama bildirim ayarlarını açar. Android'den geri gelince yaşam döngüsü gözlemcisi `status` komutuyla güncel izni okur.

Bağımsız ödevin çözümü `lib/main.dart` içinde yalnız `status == 'settings'` durumunda bir `OutlinedButton` ekler. Düğmenin eylemi `updatePermission('status')` olduğu için tekrar sistem isteği göndermez. Durum değişirse aynı widget yeniden çizilir. `busy` sırasında ikinci bir sorgu engellenir.

Alternatif olarak bir menü içinde genel durum yenileme eylemi sunulabilir. Bu ödevde koşullu düğme, tekrar denetleme ihtiyacının oluştuğu ekranda kalır. Test önce tekrar denetleme düğmesinin komutunu, ardından ayar ekranından dönünce Flutter ekranındaki izin durumunu doğrular.

Kendi tesliminde [[CALISMA_DUZENI]] kopyanda `flutter pub get` ve `flutter test` kullan. Emülatör ve fiziksel cihaz gözlemlerini ayrı kaydet.
