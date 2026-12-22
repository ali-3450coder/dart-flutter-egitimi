# Küçük uygulama çözümü

count için 4 int, title için 'Dart' String, ready için karşılaştırma bool çıkarır. Açık tiplerin var ile değiştirilmesi bu örneğin çıktı ve atama sınırlarını değiştirmez. ready hesaplandığı andaki karşılaştırma sonucudur; count sonradan değişirse otomatik yenilenmez.

Alternatif başlangıçtaki açık tipleri korumaktır. İkisi de burada doğru ve aynı statik kısıtları taşır; var türsüzlük değildir. Kodun niyeti ilk ifadeden açık değilse veya num gibi daha geniş bir kabul alanı gerekiyorsa açık türü bilinçli seç. Bağımsız ödevin hazır çözümü verilmez.
