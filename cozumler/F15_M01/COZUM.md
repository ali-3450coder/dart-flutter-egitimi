# F15_M01 küçük uygulama çözümü

`canReserve` hem negatif girdiyi hem üst sınırı kontrol eder. `booked < capacity` yerine `<=` son boş yerden sonraki isteği de kabul eder; bu sınır unit testte reddedilir. Panel testi yalnız callback sözleşmesini ölçer. Tam akış controller ile repository arasındaki bağlantıyı da ölçer. Bağımsız ödevin çözümü burada verilmez.

Önce öğrenci kopyanda kendi çözümünü dene. Bu klasördeki lib/test/integration_test dosyaları küçük uygulamanın ayrı çalışan çözümüdür.
