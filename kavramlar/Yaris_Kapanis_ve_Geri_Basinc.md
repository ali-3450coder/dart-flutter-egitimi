# Yarış, kapanış ve geri basınç

İlk öğretim: [[F06_M09]]. · İlgili: [[Stream_Donusumu_ve_Iptal]] (cancel/pause sözleşmesi, bu notun race/backpressure tartışmasının temelini oluşturur)

Aynı isolate'ta await mantıksal işlemleri iç içe geçirebilir. Son istek kazanır görünümünde sürüm kimliği eski yanıtın yazmasını engeller; dış işi iptal etmez. Her işlem korunacaksa seri protokol gerekir.

Drain yeni işi kesip kabul edilenleri bitirir. Cancel sözleşmesi hangi sonuçların bastırıldığını ve alttaki işin gerçekten durup durmadığını ayrı söylemelidir. Temizlik Future'ı beklenmeden kaynak bırakıldı denmez.

Backpressure üretimi kabul kapasitesine bağlar. Pause teslimi durdurur; işbirliği yapmayan kaynak üretmeye ve tampon büyütmeye devam edebilir. Aktif işler ile bekleyen kuyruk ayrı sınırlar ister. F06_M09 örneğinde aktif≤N, ek kuyruk0, ret açık bool sonucudur.
