# Android yaşam döngüsü ve durum geri yükleme

İlk öğretim [[F17_M03]] · Önkoşul [[Android_ADB_ve_Calisma_Zamani_Izinleri]] · İlgili: [[Android_Ag_Ilkesi_ve_Ozel_Depolama]] (geri yükleme kapsamının kalıcı dosya depolama sınırıyla tamamlanması)

Activity, Android ekran bileşenidir. Task, Android'in bu bileşenlerin geçmişini tuttuğu görevdir. Uygulama süreci, Flutter motoru ve RAM'deki Dart nesnelerini barındırır. Home'dan sonra Android görev kaydını saklarken uygulama sürecini sonlandırabilir. Aynı görevde yeni PID ve geri gelen ekran değerleri süreç ölümüyle geri yüklemeyi gösterir.

Flutter'da `restorationScopeId` kök veri kapsamını açar. `RestorationMixin` ekran kimliğini ve `restoreState` çağrısını sağlar. `registerForRestoration` her özelliği sabit anahtar altında kayda bağlar. Bir sayı için `RestorableInt`, açık/kapalı seçimi için `RestorableBool` kullanılır.

Geçici ekran seçimi geri yükleme kapsamına uygundur. Yeniden başlatmada ve görev kapatıldığında da korunması gereken kullanıcı kaydı için kalıcı depolama kullanılır. Süreç içi cache RAM'de tutulabilir ve yeni süreçte yeniden kurulur.
