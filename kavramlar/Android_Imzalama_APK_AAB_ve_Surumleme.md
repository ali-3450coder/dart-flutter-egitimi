# Android imzalama, APK, AAB ve sürümleme

İlk öğretim [[F17_M06]] · Önkoşul [[Android_Flavor_ve_Derleme_Kipi]] · İlgili: [[Android_Release_Kabul_ve_Magaza_Teslimi]] (imza/sürüm kanıtının mağaza teslim kabul kriterine bağlanması)

APK Android'e kurulabilen pakettir. AAB dağıtım sistemi için modülleri ve kaynakları paketler. Android'in APK imza şemalarını `apksigner` denetler. F17_M06'daki `jarsigner` sonucu AAB'nin `JarFile` okuma yoluna aittir. Aynı koşuda `JarInputStream` için imza manifesti ve giriş tutarlılığı uyarısı vardır. Sertifika parmak izi, imzayı beklenen açık sertifikaya bağlamak için kullanılır. Dosya özeti belirli paket baytlarını tanımlar.

`versionName` kullanıcı etiketi, `versionCode` yayın sıralamasında kullanılan sayısal koddur. Flutter `--build-name` ve `--build-number` ile proje varsayılanlarını derleme için değiştirebilir. Android paket adını ve sürüm bilgisini APK metadatasından doğrula. Üretim özel anahtarını güvenli tut. Play App Signing'de yükleme anahtarı ile dağıtım imzası ayrı rollerdir.
