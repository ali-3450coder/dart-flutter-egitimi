# Flutter InheritedWidget kapsam ve bağımlılık

İlk öğretim: [[F12_M03]]. · İlgili: [[Flutter_UI_Repository_Service_Sorumlulugu]] (bağımlılık aktarımının tükettiği katmanlı sorumluluk ayrımına geçiş)

InheritedWidget immutable bağımlılık aktarır; state ownership yerine geçmez. dependOnInheritedWidgetOfExactType en yakın tam türde atayı bulur ve context'i bağımlı kaydeder. maybeOf yoklukta null; bu dersin of sözleşmesi açık FlutterError verir. Lookup kapsamın altındaki context ile build içinde yapılır.

updateShouldNotify yeni ve eski yapılandırmadaki tüketilen alanları karşılaştırır. False normal parent rebuild'lerini engellemez; test aynı child nesnesini korumalıdır. Mutable notifier referansı taşımak notifier'a otomatik listener eklemez. Sahiplik ve dinleme ayrı kararlardır.
