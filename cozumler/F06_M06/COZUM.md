# F06_M06 çözüm gerekçesi

main.dart ilk bağımsız görevi çözer. map<int>(int.parse) bozuk metni hata olayına çevirir; handleError yalnız FormatException'ı kaydeder, where negatifleri eler. asyncMap<String> bekleme sonrası metin üretir; await for sıralı sonuçları toplar. Tam çıktı: [puan: 10, bozuk kayıt, puan: 16].

İkinci görev lifecycle.dart dosyasındadır. received ilk teslimi, cleanup temizlik bitişini denetler. İptal edilmiş abonelik 10'u almaz. Temizlik öncesi false, beklenen cancel sonrası true gözlenir. finally iptali ve controller.close'ı bekler. Gerçek kaynak açılmaz.

Alternatif: bozuk veride bütün tüketimi kesmek için await for çevresinde try/on FormatException kullanılabilir; bu politikada 8 tüketilmez. async callback'i map'e vermek Future'ları data yapar; sıralı çözülmüş String için asyncMap seçildi. Zamanlı bekleme yerine Completer kullanmak makine hızına bağımlılığı kaldırır.
