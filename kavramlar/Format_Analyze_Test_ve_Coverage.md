# Format, analyze, test ve coverage

İlk öğretim: [[F05_M09]]. · İlgili: [[Saflik_ve_Yan_Etki]] (test edilebilirlik, saf fonksiyon/yan etki ayrımına dayanan bir sözleşmedir)

Format yerleşimi; analyzer statik dil/tip sorunlarını; lint seçilen mühendislik kurallarını; test gerçek sözleşme beklentisini denetler. group kayıt grubu; setUp her testin ön koşulu; tearDown başarısız testten sonra da temizlik fırsatıdır. expect actual ile matcher'ı karşılaştırır; throwsA için fonksiyon çağrısını closure ile ertele. Coverage yürütülen satırları sayar, doğruluk garantisi vermez. Metadata annotation araçlara sabit bilgi sunar; build_runner yalnız gerekçeli kod üretimi ihtiyacında seçilir. F05 bütünleşik kabulü dersin Bölüm 8'indedir ve çözümsüzdür.
