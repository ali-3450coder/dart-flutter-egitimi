# UTF-8, JSON ve CSV katmanları

İlk öğretim: [[F05_M05]]. · İlgili: [[String_ve_Unicode]] (byte→UTF-8→String katmanı, String'in UTF-16 temsiline dayanan bir zincirdir)

Byte → UTF-8 → String → biçim ayrıştırma → şema doğrulama → uygulama verisi. Bir katmanın başarısı sonrakini kanıtlamaz. Bozuk UTF-8'i kayıplı göstermek özgün veriyi onarmak değildir. JSON decode dynamic sonuç üretir; alan tipi/null/unknown key politikasını uygulama belirler. CSV ayıracı tırnak içinde içerik olabilir; split tek başına parser değildir.

F05_M05'in dört durumlu CSV örneği yalnız orada yazılı gramer ve 4096 UTF-16 kod birimi sınırı içindir; RFC/genel üretim parser garantisi yoktur. Dosya boyutu/akış, açık kaynak kapatma ve kısmi hata ayrı tasarım konularıdır. [[Dosya_Yolu_ve_Guvenli_Sinir]] ve F05_M06.
