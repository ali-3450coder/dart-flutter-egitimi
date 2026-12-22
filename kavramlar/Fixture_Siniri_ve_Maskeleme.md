# Fixture sınırı ve maskeleme

İlk öğretim [[F08_M05]]. Önkoşul [[Kismi_Basari_ve_Hata_Sahipligi]] ve [[Bounded_JSONL_Akisi]]. · İlgili: [[Dosya_Yolu_ve_Guvenli_Sinir]] (lexical containment/TOCTOU ilkesinin ilk kurulduğu not; burada LogScope fixture köküne genişletilir)

Lexical containment (yazımsal kapsam) normalize edilmiş yolun izinli kökün bileşenleriyle başlayıp başlamamasıdır. String startsWith tek başına fixtures_evil kardeşini yanlış kabul edebilir. Bu denetim fiziksel linki tanımaz. followLinks:false ile kök/atalar/alt dizinler/son dosya türleri ayrıca doğrulanır; sadece leaf denetimi yeterli değildir. Ham input'taki link/.. segmenti normalize olurken kaybolabileceği için önceki temsilde de link denetimi gerekir.

TOCTOU, doğrulama ile açmanın aynı atomik işlem olmamasıdır. Sentetik fixture ağacı işlem boyunca değişmiyor varsayımı bu protokolün sınırıdır; standart path kontrolünü OS sandbox diye tanıtma.

Veri minimizasyonu gereksiz alanı hiç çıkarmamaktır. Maskeleme ise şemada belirlenmiş hassas alanı sabit bir görünümle değiştirmektir. İkisi de şema sınırına bağlıdır: label içinden sır arayan evrensel detektör değildir. LogScope yalnız aggregate verir; ayrı helper maskesi CLI message alanı doğurmaz. Şifreleme, hash ve anonimleştirme aynı işlem değildir. Öğrenci ödevi yalnız kamusal alanlarla yeni Map kurar; girdi alias'ını korumaz.
