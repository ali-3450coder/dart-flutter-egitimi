# Kanıta dayalı teknik savunma

İlk öğretim: [[F07_M08]]. Önceki araçlar: [[Profil_ve_Olcum_Kaniti]], [[Karmasiklik_ve_Indeks_Maliyeti]]. · İlgili: [[Test_Katmanlari_ve_Kanit_Siniri]] (bir kanıt türünün diğerinin yerine geçmemesi ilkesi, test katmanları arasındaki kanıt sınırında aynı şekilde uygulanır)

Tetikleyici somut girdidir; gözlem gerçek çıktı/hata veya profiler verisidir; hipotez yanlışlanabilir dar açıklamadır. Test davranış sözleşmesini, CPU örnekleri aday stack'leri, Stopwatch seçilen duvar-süresi sınırını gösterir. Birinin kanıtı diğerinin yerine geçmez.

RED özgül kusuru reddeden test, GREEN aynı sözleşmenin onarım sonrası geçmesidir. Regresyon mutasyonu testin o kusura duyarlılığını sınar; her olası kusura duyarlılık kanıtı değildir.

Teknik savunma sözleşme → gerçek kanıt → dar değişiklik → aynı doğruluk testleri → ham ölçüm → maliyet/karar zinciridir. Medyanın yanında ham süre, girdi, mod ve ölçüm sınırı saklanır. Daha hızlı yanlış sonuç reddedilir. Ölçüm yeterli değilse karar ertelenir; ölçülmemiş hedef başarı sayılmaz. Öğrenci faz kabulünün kendi profil/kaynak/test/ölçüm kanıtlarını üretir.
