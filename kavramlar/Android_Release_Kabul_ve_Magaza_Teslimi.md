# Android release kabulü ve mağaza teslim hazırlığı

İlk öğretim [[F17_M07]] · Önkoşul [[Android_Imzalama_APK_AAB_ve_Surumleme]] · İlgili: [[Tasinabilirlik_Kaniti_ve_Erisim_Engeli]] (mağaza kabul kanıtının taşınabilirlik kanıt taksonomisiyle genelleşmesi)

Release smoke testi belirli bir APK'nın kurulup açılmasını ve kritik bir kullanıcı akışının tamamlanmasını ölçer. APK özeti, paket adı, sürüm ve hedef API/ABI gözlemi tekrar üretilebilir kılar. Fiziksel cihaz kabulü cihazın donanım ve sistem koşullarında ayrı yürütülür. Emülatörde kurulan yerel release APK ile mağazadan dağıtılan paket ayrı kanıt gerektirir.

Mağaza hazırlığı AAB kimliği, sürümü, imzası, güncel hedef API koşulları, beyanlar ve mağaza varlıklarını kapsar. Yetkili test dağıtımı ve gerçek yayın ayrı işlemlerdir.
