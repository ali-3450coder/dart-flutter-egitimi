# ChainLens ilk kararlar

- R1. Beklenen ağ yapılandırmadan gelir. Uyuşmazlıkta kayıt gösterilmez.
- R2. Blok, işlem ve cüzdan görünümü her kaydın hangi sağlayıcı ve gözlem anından geldiğini gösterir.
- R3. RPC hatası, gecikmiş veri ve etkin zincir değişimi farklı geri bildirimlerle gösterilir.
- R4. Görünüm salt okunurdur. Özel anahtar, kurtarma sözcüğü veya işlem yayımlama işlemi içermez.

ADR 001. Veri kökenini bloktan ayrı alan grubu olarak taşı. Kaynak etiketi seçilen bağdaştırıcı yapılandırmasından, bu ilk dilimdeki gözlem anı sentetik kayıttan gelir. Gerçek sistemde kayıt alınma saati istemci tarafından ölçülür, varsa ağın blok zamanı ayrı tutulur. Tek bir köken metnine birleştirmek filtreleme ve eski veriyi saptamayı zorlaştırır.

İlk dilim yerel blok ve kökeni kontrol eder. Cüzdan ve işlem doldurma, RPC hatası ve reorg sonraki dilimlerdir. Bir sonuç uyuşmazsa kullanıcıya yanlış ağ verisi yerine açık hata gösterilir.
