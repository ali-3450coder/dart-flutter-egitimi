# Flutter Theme ve tasarım sistemi

İlk öğretim: [[F10_M06]]. · İlgili: [[Flutter_Metin_Font_ve_Gorsel]] (tema token'larının metin/görsel sunumda kullanıldığı sonraki modül)

ThemeData ortak Material stil verisidir; ColorScheme renkleri
anlam rollerine ayırır. primaryContainer yüzeyi onPrimaryContainer ön planıyla eşleştir.
Theme.of(context) context üstündeki en yakın Theme'yi okur; aşağıda yeni oluşturduğun
Theme'yi üst context göremez. Alt widget veya Builder alt context sağlar.

MaterialApp theme/darkTheme verisini themeMode ile seçer. light/dark açık seçim,
system platform tercihidir; darkTheme yoksa theme verisine dönülür. Seed belirli bir
sonuç hex rengine eşit olma sözleşmesi değildir. Tema token'ı ortak karar, bileşen tekrar
kullanılan yapıdır. Bunlar tüm erişilebilirlik ve platform adaptasyonunun kanıtı değildir.
Material ve Cupertino ayrı tasarım dilleridir; MaterialApp bütün bileşenleri otomatik
Cupertino'ya dönüştürmez. Yanlış context sessiz renk hatası oluşturabilir; testle ölç.
