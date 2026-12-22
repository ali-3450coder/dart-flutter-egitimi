# F06_M03 çözüm gerekçesi

main.dart tam bağımsız çözümdür. readScore, okuma bitmeden parse yapmaz; negatif kontrol parse sonrasındadır. showScore await noktasını try içinde tutar; FormatException seçili kurtarma, diğer hatalar raporlama yoludur. finally başarı/hata ayrımı olmadan bitişi bildirir. main döngüsündeki await bir deneme bitmeden diğerini başlatmaz.

Alternatif: hata politikası gerekmeyen yalın bir sarmalayıcı async eklemeden Future döndürebilir. Burada parse ve RangeError denetimi için async gövde anlaşılırdır; showScore içindeki await yerel catch/finally sınırı için gereklidir. keyfî gecikme sıralama çözümü değildir.

Gerçek çıktı (exit 0):

```text
Puan: 42
Deneme bitti
Geçersiz sayı
Deneme bitti
Reddedildi: RangeError
Deneme bitti
```
