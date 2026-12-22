# Dosya yolu ve güvenli sınır

İlk öğretim: [[F05_M04]]. · İlgili: [[Terminal_ve_Yollar]] (göreli/mutlak yol ayrımı, burada güvenli sınır tartışmasının temelini oluşturur)

String path konum adıdır; File/Directory başvurusu kurmak diskte öğe oluşturmaz. createSync gerçek işlem yapar; uzantı entity türü değildir. Göreli yol çalışma dizinine bağlı, absolute gösterim mutlak ama varlık/güvenlik kanıtı değildir.

Lexical denetim yol metnini/bileşenlerini sınar; canonical çözümleme mevcut hedefin link yönlendirmelerini çözer. startsWith kök benzer isimli kardeşi kabul edebilir; link gerçek hedefi dışarı taşıyabilir. Kontrol ile kullanım arasında root/link değişirse TOCTOU yarışı kalır. Dart File nesnesi güvenli açılmış işletim sistemi handle'ı değildir.

Modül API'si yalnız güvenilen temp kökte tek ASCII .txt adı ve mevcut normal dosya seçer; genel sandbox değildir. Windows hostta symlink oluşturma OS 1314 nedeniyle yapılamadı; canlı link savunması kanıtı yoktur. Recursive delete yalnız bu koşumda üretilmiş, canonical parent/tür/adı doğrulanmış temp kökte kullanılır; önek sahiplik sertifikası değildir.
