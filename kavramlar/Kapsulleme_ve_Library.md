# Kapsülleme ve library sınırı

İlk öğretim: [[F04_M04]] · [[MOC_Dart]] · İlgili: [[Import_Export_ve_Paket_Siniri]] (library-private ad görünürlüğü, paket sınırı/import-export tartışmasının temelidir)

Kapsülleme, geçerli durumun hangi işlemlerle değişeceğini API üzerinden tanımlamaktır. Alt çizgiyle başlayan ad sınıfa değil library'ye özeldir. Bir Dart dosyası, ona bağlı part dosyalarıyla tek library'dir; import iki library'yi birleştirmez.

Getter okuma, setter yazma davranışıdır. Dış kullanım alan erişimi gibi görünür; gövdeleri çalışır. Doğrulamayı atamadan önce yap; yalnız getter sunmak, dönen değişebilir nesneyi değişmez yapmaz. Özel bir Map'i getter ile aynen vermek, dış yazım yolunu yeniden açar.
