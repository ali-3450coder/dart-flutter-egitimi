# Kurucu ve başlangıç sırası

İlk tam öğretim: [[F04_M02]]. Önkoşul: [[F04_M01]]. · İlgili: [[Factory_Const_ve_Yonlendirme]] (generative kurucunun başlangıç sırası, factory yönlendirmesinin önkoşuludur)

Adlı kurucu oluşturma amacını adlandırır; adlı parametre girdiyi adıyla eşler. Birbirinden bağımsız seçimlerdir. final alanın başlangıcını gövdeye bırakma: this parametresi, bildirim veya initializer list kullan.

Sample deneyi argüman → alan bildirimi başlangıcı → initializer list → gövde sırasını gösterir; late/kalıtım bu deneyin kapsamında değildir. Initializer sağında parametre kullanılabilir, nesnenin this üyelerine erişilemez.

Assert kapalıyken koşulu bile hesaplanmaz; zorunlu giriş doğrulamasını if/throw gibi her kipte çalışan denetimle uygula. Kurucu gövdesinin reddi daha önceki initializer hesaplarını geri almaz. Yan etkili başlangıçta bunu hesaba kat.

[[MOC_Dart]]
