# Android ADB ve çalışma zamanı izinleri

İlk öğretim [[F17_M02]]. · İlgili: [[Android_Yasam_Dongusu_ve_Durum_Geri_Yukleme]] (izin durumunun süreç ölümü/geri yükleme senaryosuyla takip edilmesi)

ADB istemci, host sunucusu ve Android hedefindeki `adbd` sürecinden oluşur. `adb devices -l` hedef durumunu ve ayrıntılarını listeler. `adb -s SERI` sonraki komutu seçilen hedefe gönderir. Sanal cihaz bir Android sistem görüntüsünü çalıştırır. Fiziksel cihaz ayrıca üretici arayüzünü, bağlantı sürücüsünü ve gerçek donanımı sınar.

Manifest bildirimi uygulamanın isteyebileceği izni tanımlar. Çalışma zamanı izin istemi kullanıcı kararını alır. Önce geçerli erişimi denetle. Android açıklama öneriyorsa özelliğin yararını belirt ve ikinci isteği kullanıcıya bırak. İstem tekrar gösterilmiyorsa ayarlar için açık bir eylem sun. Android'den dönünce izni tekrar oku. İzne bağlı olmayan işlevleri erişilebilir tut.

`shouldShowRequestPermissionRationale` açıklama gerekip gerekmediğinin sinyalidir. Tek başına kalıcı ret göstergesi olarak yorumlanamaz. `dumpsys` sistem durumunu laboratuvarda incelemeye yarar. Ürün kararı, Android'in izin API'leri ve uygulamanın izin akışıyla kurulur.

[ADB](https://developer.android.com/tools/adb) · [Çalışma zamanı izinleri](https://developer.android.com/training/permissions/requesting).
