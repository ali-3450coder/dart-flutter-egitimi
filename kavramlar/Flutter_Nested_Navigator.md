# Flutter nested Navigator

İlk öğretim [[F11_M09]]. · İlgili: [[Flutter_Widget_Testi_ve_Keys]] (GlobalKey kimlik/null sözleşmesinin nested Navigator'daki somut kullanımı)

Root Navigator dış akışı; child Navigator kendi iç sayfalarını tutar.
Navigator.of(context) en yakın, rootNavigator:true en dış NavigatorState'i seçer. Context'in
bir widget'ı üretmesi onun altındaki Navigator'ı görebildiği anlamına gelmez.
NavigatorPopHandler tek aktif child geri alabiliyorken normal dış geri isteğini child'a yönlendirebilir.
maybePop true işlenmiş istektir; root kesin kapandı demek değildir. İç ve dış köktefalse ayrı ölçülür.
GlobalKey State ömründe sabit kalır; currentState child kaldırılmışsa null olabilir. Eski callback
context.mounted denetimi geçersiz ancestor aramasını engeller. Yeni akış yeni childState ile başlar.
İç imperative route değişimi URL eşlemesi veya restoration üretmez; bunlar ayrı açık sözleşmelerdir.
