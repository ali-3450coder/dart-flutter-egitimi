# F07_M06 küçük uygulama çözümü

label(int value, {String prefix = 'value'}) önceki label(7) çağrısını ve value=7 çıktısını korur. Named opsiyon varsayılanla eklendiği için bu basit fonksiyonun mevcut çağrı noktaları değişmez; yeni tüketici prefix:'sayı' seçebilir. Required parametre eklemek eski çağrıyı kırardı. Başka tipte public callback'e atama gibi daha geniş API kullanım yüzeyleri ayrıca incelenmelidir; bütün Dart API değişimlerine otomatik minor hükmü verilmez.

Bu çözüm yalnız yönlendirilmiş label uygulamasıdır. Bağımsız magnitudeAll paket değişimi burada veya testlerde uygulanmaz.
