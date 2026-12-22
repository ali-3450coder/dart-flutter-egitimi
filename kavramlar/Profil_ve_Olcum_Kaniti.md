# Profil ve ölçüm kanıtı

İlk öğretim: [[F07_M03]]. Önkoşul: [[F06_M08]], [[Derleme_Hedefi_ve_Runtime]], [[Referans_GC_ve_Kaynak_Omru]]. · İlgili: [[Karmasiklik_ve_Indeks_Maliyeti]] (doğruluk önce saptanır, büyüme/maliyet modeli ancak sonra bu ölçüm disipliniyle sınanır)

CPU sampling çalışan çağrı yığınlarından örnek toplar. Inclusive alt çağrıları içerir, exclusive fonksiyonun kendi çalışmasını ayırır. Örnek yoğunluğu sıcak iş adayıdır; gereksizliği kod/girdi sözleşmesiyle ayrıca değerlendirilir. Stack indeksleri functions tablosuna eşlenir; çağrı sayısı veya kesin süre sayılmaz.

Benchmark belirlenmiş işi ölçer. İki sürümün sonucu bağımsız beklentiye eşit olmalı; ısınma ve ham örnekler/medyan birlikte raporlanır. Sonuç tüketilmezse ölü kod eleme hesabı kaldırabilir. GC, scheduler ve profil aracı deney koşullarına etki eder.

JIT profili AOT/Flutter üretim cihazının kanıtı değildir. Flutter profile mod tanı amacı taşır; release dağıtım modudur. Profil adayı seçme, doğruluk ve süre karşılaştırması ayrı kanıt zinciridir. Boş CPU verisi yerine Stopwatch'u profil diye yeniden adlandırma.
