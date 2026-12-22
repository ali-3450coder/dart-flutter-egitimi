# Android ağ ilkesi ve uygulamaya özel depolama

İlk öğretim [[F17_M04]] · Önkoşul [[Android_Yasam_Dongusu_ve_Durum_Geri_Yukleme]] · İlgili: [[Android_Flavor_ve_Derleme_Kipi]] (ağ/depolama politikasının flavor'a göre farklılaşabilmesi)

Android'in ağ güvenliği yapılandırması, destekleyen istemciler için cleartext kurallarını hedefe göre uygulayabilir. Uygulama manifesti XML kaynağını bağlar. Aynı adlı kaynak debug kaynak kümesinde yerel test hedefini açarken ana kaynak release için temel politikayı sağlar. Bir HTTP istisnası trafik şifrelemesi sağlamaz. Üretim bağlantıları HTTPS ve geçerli sertifika doğrulaması kullanır.

`filesDir` uygulamanın özel iç depolama dizinidir. Bu dosyalar RAM'deki State ve Android'in ekran geri yükleme verisinden ayrı yaşar. Süreç yeniden başlayınca uygulama bunları tekrar okuyabilir. Kullanıcının uygulama verisini temizlemesi ve kaldırma yerel kopyayı siler. `cacheDir` ise yeniden üretilebilir dosyalar içindir ve Android gerektiğinde içeriğini temizleyebilir. Dışarı paylaşılacak dosya için kullanıcı kontrollü bir paylaşım veya belge API'si seçilir.
