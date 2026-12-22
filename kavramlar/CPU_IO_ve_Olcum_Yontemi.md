# CPU, I/O ve ölçüm yöntemi

İlk öğretim: [[F06_M08]]. Önce [[Isolate_Mesajlari_ve_Tasinabilirlik]]. · İlgili: [[Yaris_Kapanis_ve_Geri_Basinc]] (ölçüm disiplini, geri basınç/race senaryolarında zamanlama iddialarını sınarken de geçerlidir)

CPU-bound hesap baskınlığı, I/O-bound dış işlem bekleme baskınlığıdır. async CPU döngüsünü ayrı isolate'a taşımaz. Timer yapay beklemedir; gerçek dosya okuması değildir.

Stopwatch start/stop arası geçen süreyi biriktirir. reset birikimi sıfırlar, çalışıyor durumunu değiştirmez. elapsed Duration; elapsedMicroseconds int mikrosaniye verir. 0 kısa ölçümde mümkündür.

Karşılaştırma: aynı iş/doğru sonuç, açık zaman aralığı, rapor dışı ısınma, tekrarlı örnek ve medyan. Isolate.run her çağrıda yeni worker oluşturur; uçtan uca maliyeti ve değişken JIT/cache etkisi vardır. Daha hızlı olma koşulu metodoloji testi değildir.

Gerçek async File.readAsBytes OS cache'inden de karşılanabilir; küçük sıcak dosya ölçümü soğuk disk benchmarkı sayılmaz. UTF-8 byte bütünlüğü zaman aralığından sonra doğrulanır; geçici dizin finally silinir.
