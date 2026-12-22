# F16_M05 yönlendirmeli uygulama çözümü

`lib/main.dart` içindeki `movingLayer` üç yol döndürür. Widget yolu değer değiştikçe yeni çizici kurar. Çizim yolu animasyonu doğrudan `CustomPainter` bildirimine bağlar. Sınır yolu aynı çiziciyi `RepaintBoundary` ile sarar ve hareketli çizimi sabit fondan ayırır.

Bu dizinde `flutter pub get --offline` ve `flutter test --no-pub --reporter=expanded` çalıştır. Sınır testinde fon sayacının ilk geçişten sonraki iki animasyon adımında değişmediğini gör. Ürün kodunda maliyetli bir sahneyi bütünüyle sınırlarla doldurmadan önce hangi katmanın gereksiz boyandığını ölç.
