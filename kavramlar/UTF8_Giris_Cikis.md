# UTF-8 giriş çıkış

İlk öğretim: [[F00_M05]]. · İlgili: [[String_ve_Unicode]] (UTF-8 bayt katmanı, String'in UTF-16 mantıksal gösterimine burada bağlanır)

Unicode karakter kimliklerini, UTF-8 bayt dönüşümünü belirler. stdin.readLineSync için encoding: utf8 giriş dönüşümünü seçer; stdout.encoding = utf8 bu süreçte çıkış dönüşümünü belirler. Boş satır boş metin, hiç veri gelmeden EOF ise null üretir. Doğru kodlama veri doğrulaması değildir.

[[MOC_Dart]].
