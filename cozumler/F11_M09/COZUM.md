# F11_M09 küçük uygulama çözümü

[[F11_M09]] başlangıcı child-back eyleminde rootNavigator:true ile doğrudan pop yapar ve bütün
akışı kapatır. lib/main.dart çözümünde bu tek eylem en yakın Navigator.maybePop<void>() ister.
Böylece childroot görünür,StudyFlow korunur. Açık Akışı kökten kapat eylemi root pop olarak kalır.
Alternatif olarak childkey dışarıdan verilebilir; fakat child'ın kendi context'i zaten doğru Navigator
kapsamındadır. Gereksiz key yaymak yerine yerel context daha küçük bağımlılıktır. Dış handler ise
kendi context'i child'ın üstünde olduğu için sahip olduğu childKey'e ihtiyaç duyar.
Aynı nested_test.dart başlangıçta RED,çözümde GREEN. Çalışma öğrenci kopyasında yapılır;
Hesap ayarları bağımsız ödevinin çözümü bu notta verilmez.
