# Widget testi ve kimlik anahtarları

İlk öğretim: [[F09_M08]]. · İlgili: [[Widget_Finder_Gesture_ve_Frame]] (Finder/kare ölçümü sözleşmesinin bu testteki temelinin ileri fazda derinleşmesi)

Önkoşullar: [[F09_M04]],
[[Flutter_State_Yasam_Dongusu]], [[Flutter_BuildContext_Kapsami]].
Widget testi kontrollü Flutter test ortamında ağacı kurup etkileşim/yeniden çizim
ve beklentiyi ölçer. testWidgets WidgetTester verir; pumpWidget kökü kurar,
tap olayı yollar, pump planlanan kareyi işler. Finder adayı seçer; matcher beklenen
sayı/değer sözleşmesini değerlendirir. Golden testi piksel karşılaştırmasıdır;
widget beklentisi veya platformda gerçek uygulama koşumuyla aynı kanıt değildir.

ValueKey değer eşitliği ile aynı parent'ın kardeşlerini eşler; aynı tipin sırası
değişirken State'i mantıksal kayda bağlar. GlobalKey bütün ağaçta tek konum içindir;
aynı nesne aynı karede başka parent'a taşınırken State korunabilir. Anahtarı her
build'de yeniden üretmek kimliği kaybettirir. currentState/currentContext bağlı
widget yoksa null olur; elde tutulan eski referans dispose sonrası kullanılmaz.
M08 ölçümü iki kardeş sıralaması, aynı-kare reparent ve duplicate-key reddidir;
performans üstünlüğü veya platform UI doğrulaması değildir.
