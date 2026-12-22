# Sonuç zarfı çözümü

Yanıt kimliğinin önce tam sayı türünde, sonra beklenen değerde olduğunu denetle. Bir başarı zarfında hata anahtarının bulunması sözleşme ihlalidir. Anahtarın değeri boş olsa bile `containsKey` varlığını görür. Başarısız dalları erken reddetmek, sonuç dönüşünü tek yerde tutar.

Bu dizinde `dart check.dart` çalıştır.
