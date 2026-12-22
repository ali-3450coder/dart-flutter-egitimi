# F07_M07 — Gerekçeli FFI çözümü

[[F07_M07]] bağımsız ödevi. Önce öğrenci kopyasında dene.

homework.dart tam referans uygulamadır; NativeBuffer.read'i çağırmadan kendi sınırını kurar. length guard native Uint32 dönüşümünden önce çalışır. destroy binding'i tahsisten önce çözülür; böylece eksik bırakma sembolü belleğe sahip olduktan sonra fark edilmez. create native Pointer<Uint8> Function(Uint32) ve Dart Pointer<Uint8> Function(int) olarak aynı C imzasını anlatır. destroy Void/void ve aynı pointer tipiyle eşlenir. Null pointer'da StateError ile çıkılır; var olmayan tahsis bırakılmaya çalışılmaz.

try içinde failAfterAllocation:true kontrollü işleme hatası üretir. asTypedList(length) ödünç görünüm oluşturur; yeni Dart listesi sondan başa doğru bilinen for/index/add yapılarıyla doldurulur. index=length-1 son elemandır; index>=0 ilk elemanı dahil eder; index-- geriye ilerler. return önce kopyayı hesaplar, finally aynı DLL'in destroy çağrısını tam bir kez tamamlar, sonra liste çağırana gider. Liste native belleği paylaşmaz. İşleme exception'ında aynı finally çalışır; DLL çökmesi veya process sonlandırması için iyileşme sözü verilmez.

Alternatif: güvenli kopyayı oluşturup bilinen liste işlemleriyle ters çevirmek; yine view bırakıldıktan sonra okunamaz. Yalnız orijinal adaptörü çağırmak dönüşümü yapabilir ama bu ödevin öğrencinin FFI sahipliğini kendisinin kurması ölçütünü karşılamaz. Bu nedenle referans ayrı binding ve cleanup içerir. Yeni C API veya allocator eklenmedi.

homework_contract.dart1/4/16 ters içeriği, kopya bağımsızlığını, guard reddini ve başarı/işleme-hatası yollarında canlı0'ı sınar. C create(0)==nullptr sözleşmesi ayrıca sınanır; gerçek allocation failure tetiklenmez, wrapper'ın NULL dalı kaynak incelemesinin kapsamındadır. Öğrenci sürücüsü de geçici referans kopyada gerçekten çalıştırılır. Bu üretim kanıtı öğrenci başarısı değildir.

`python -X utf8 code/F07_M07/check.py homework` kökten DLL hazırlığını, tam referans örneğini, sözleşmeyi ve öğrenci test sürücüsünü çalıştırır. Test sonucu kaynakta doğru ABI/finally/görünüm ömrünü inceleme gereğini kaldırmaz.

## Saf Dart yardımcı görevi

main.dart ilk guard'da uzunluğu1..16 ile sınırlar; böylece boş veya fazla veri sessiz kabul edilmez. total0 toplamanın başlangıcıdır. for her int'i0..255 aralığında doğrular, sonra toplama ekler. Liste değişmez; sonuç en fazla4080'dir. RangeError.range gerçek değer/alt/üst/parametre adı taşır. Erken reddin sebebi List<int>'in byte garantisi taşımamasıdır. Hiçbir native tahsis gerekmediği için saf Dart seçildi.

Alternatif: önce her byte'ı doğrulayıp sonra fold ile topla; iki geçiş bu küçük sınırda çalışsa da ek dolaşım ve yeni yapı öğretimi gerektirir. Mevcut tek döngü okunur ve kontrol edilebilirdir. Native pointer döndürmek çözüm değildir; ömrü dışarı taşır ve görev bunu gerektirmez.

Kökten `dart cozumler/F07_M07/main.dart` toplam:10; `dart cozumler/F07_M07/contract.dart` geçerli uç değerleri ve hata senaryolarını denetler. Bu üretim kanıtı öğrencinin başarısı değildir.
