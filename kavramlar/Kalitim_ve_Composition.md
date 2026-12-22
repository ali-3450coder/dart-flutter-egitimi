# Kalıtım ve composition

İlk öğretim: [[F04_M07]] · [[MOC_Dart]] · İlgili: [[Mixin_ve_Uygulama_Sirasi]] (extends/composition temeli, mixin'in with zincirindeki uygulama sırası tartışmasının önkoşuludur)

extends bir sınıftan instance uygulama ve alt tür ilişkisi devralır; kurucular devralınmaz. Override dinamik alıcının davranışını seçer; super belirli üst uygulamaya yönelir. Super parametresi üst kurucuya giriş aktarır, ikinci bir alan yaratmaz.

Composition başka nesneyi alan olarak tutar; otomatik alt tür ilişkisi kurmaz. Aynı interface uygulanarak ortak istemci korunabilir. Paylaşılmış değişebilir bileşen birden çok sarmalayıcıyı etkiler; final başvuru derin değişmezlik değildir.

Object.noSuchMethod varsayılanı NoSuchMethodError atar. Invocation çağrının ad/tür/argüman bilgisini taşır; dynamic yalnız statik denetimi erteler, eksik üyeyi oluşturmaz.
