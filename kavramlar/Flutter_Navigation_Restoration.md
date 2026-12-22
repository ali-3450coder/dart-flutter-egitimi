# Flutter navigation restoration

İlk öğretim: [[F11_M10]]. · İlgili: [[Depolama_Dosya_Anahtar_Deger_Veritabani]] (bellek State'i ile kalıcı restoration bucket'ı arasındaki ayrımın genel bellek/kalıcılık ilkesiyle paralelliği)

Router restoration, currentConfiguration değerini parser üzerinden kaydeder ve geri kurarken setRestoredRoutePath çağırır. Bu eski State nesnesini yaşatmaz; yeni nesneleri veriyle kurar.

RestorationMixin, sabit restorationId ile scope içinde bucket bulur; restoreState içinde RestorableProperty kaydedilir, sahibi dispose eder. Navigator/Page restoration kimlikleri sayfa durumunun yanlış ekrana sızmasını engellemelidir.

F11_M10 politikası şartlıdır: `/` seçimsizdir; açık geçerli URL seçimi ve açık geçersiz URL hatası eski route'u ezer. Browser reload, framework restartAndRestore ve OS process death farklı kanıt ister. Sayaç restoration kalıcı öğrenme/veritabanı kaydı değildir.

URI gramerinde query/fragment içeriğinin boş olması bileşenin yokluğunu göstermez. hasQuery/hasFragment ile varlığı denetlenir: /? ve /# nötr / değildir, açık geçersiz girdidir; restore edilmiş eski başarı route’unu canlandırmaz.
