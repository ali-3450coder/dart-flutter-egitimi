# F12_M05 çözüm gerekçesi
Kurucu verilen repository nesnesini saklar; somut bellek nesnesi kurmak dış seçimi yok sayar. Test cevabını değiştirmek hatayı gizler.
Bağımsız ödev ValidatedFakeCatalogRepository içindedir: trim ve boş ad denetimi eklemeden önce yapılır; reddedilen giriş listeyi değiştirmez. Her örneğin ayrı listesi ve dışarıya immutable snapshot vardır. Alternatif: mevcut Fake sınıfını öğrenci kopyasında genişlet; üretim repository sözleşmesini sadece test kolaylığı için büyütme.
