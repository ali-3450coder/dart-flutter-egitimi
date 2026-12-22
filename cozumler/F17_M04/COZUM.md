# F17_M04 — Android ağ politikası hatasını göster

`lib/main.dart` içindeki `_run` metodu `PlatformException.code` alanını okur. `cleartext_blocked` için açık bir engel metni gösterir. Diğer hata kodları mevcut genel hata biçimini kullanır. Ağ politikası ve özel dosya işlemleri Android tarafındaki aynı kodla çalışır.

Çözüm dizininde `flutter pub get` ardından `flutter test --no-pub --reporter=expanded` çalıştır. Platform kanalı widget testinde taklit edilir. Debug ve release cihaz davranışı için dersin emülatör koşusunu kullan.
