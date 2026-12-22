# Golden baseline, font ve platform

İlk öğretim [[F15_M04]]. · İlgili: [[Integration_Cihaz_Senaryosu_ve_Kanit_Siniri]] (piksel kanıtının cihaz/runtime kanıt sınırıyla tamamlanması)

Baseline incelenmiş masterPNG,aday güncel render,diff piksel farkıdır. Update-goldens güncel görüntüyü master'a yazar;normal test onu değiştirmeden karşılaştırır. Sürekli update gerçek regression kapısı değildir.

Fontun byte'ları,family seçimi,OS/SDK/engine,DPR,viewport,textscale,yön,state ve animasyon görseli etkiler. Ahem test fontu kareler çizer;gerçek font için FontLoader/rootBundle ve açıkfamily gerekir. Aynıfont platform/sürüm farkını evrensel yok etmez.

RepaintBoundary yakalama sınırıdır;tümekran değildir. DPR1'de320mantıksalpiksel320fizikselpiksel olur. LocalFileComparator çözülenPNGpiksellerinde exactmatch ister;bytehash ayrı bütünlük kontrolüdür. Golden davranış/semantics/cihaz/serverkanıtı değildir. Bağlantılar [[F15_M03]] frame/finder,[[F09_M02]] assets/fonts,[[F15_M01]] test sınırı.
