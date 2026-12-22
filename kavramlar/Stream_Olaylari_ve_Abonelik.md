# Stream olayları ve abonelik

İlk öğretim: [[F06_M05]]. Önkoşul: [[Async_Await_ve_Hata_Sahipligi]]. · İlgili: [[Stream_Donusumu_ve_Iptal]] (dinleme/iptal sözleşmesi, stream dönüşümü ve iptal notunda derinleşir)

Stream<T> zaman içinde data(T), error(Object ve StackTrace), done olaylarını taşır. Error her kaynakta son anlamına gelmez. listen StreamSubscription döndürür; onError hatayı sahiplenir, cancelOnError true ilk hatada iptal eder. await for normal done'da biter, hatada aboneliği iptal edip dışarı fırlatır.

StreamController üreticidir: add/addError/close. cancel tüketiciyi ayırır; Future'ı kaynak temizliği bitişini temsil edebilir. onDone iptal edilmiş aboneliğe gelmez. Normal tek-abonelik controller ömrü boyunca bir kez dinlenir. fromIterable gibi factory'lerin ayrıca tanımlanan sözleşmeleri olabilir.

Broadcast birden fazla dinleyici destekler; dinleyicisiz eklenen olayları ve geç tüketici için geçmişi saklamaz. Bir dinleyicinin iptali diğerini durdurmaz. Başlangıç/kapanış ve gerçek kaynağın bırakılması ayrı sahiplik kararlarıdır.
