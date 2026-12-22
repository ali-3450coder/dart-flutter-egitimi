# Android flavor ve derleme kipi

İlk öğretim [[F17_M05]] · Önkoşul [[Android_Ag_Ilkesi_ve_Ozel_Depolama]] · İlgili: [[Android_Imzalama_APK_AAB_ve_Surumleme]] (derleme kipinin dağıtım imzası/sürümleme adımından ayrı yönetildiği sınır)

Product flavor, uygulamanın ortam veya ürün yapılandırmasını seçer. Android'de bir flavor ve bir build type birleşerek build variant üretir. Örneğin `demoDebug` ve `demoRelease` aynı flavor'ın iki varyantıdır. `applicationIdSuffix` farklı flavor'ların farklı kimlikle birlikte kurulmasını sağlayabilir. Flavor kaynak kümesi aynı isimli Android kaynağına farklı değer verebilir.

Flutter `appFlavor` ile seçili flavor adını, `kReleaseMode` ve `kProfileMode` gibi sabitlerle derleme kipini verir. Yapılandırma seçimini flavor'a, geliştirme ve profil araçlarını uygun moda bağla. Bilinmeyen flavor için güvenli bir hata durumu üret. Dağıtım imzası derleme kipinden ayrı yönetilir.
