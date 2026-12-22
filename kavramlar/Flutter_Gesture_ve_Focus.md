# Flutter gesture ve focus

İlk öğretim: [[F11_M01]]. · İlgili: [[Flutter_Controller_Sahipligi]] (FocusNode ve controller'ın aynı State-sahiplik-dispose örüntüsünün tekrarı)

GestureDetector tanınmış pointer hareketini callback'e çevirir;
Focus klavye hedefini yönetir. Biri diğerini otomatik kurmaz. İş eylemini ortak fonksiyonda tut.
Gesture arena tanıyıcı rekabetidir; opaque hit test alanını değiştirir, parent tap garantisi vermez.
FocusNode State'te bir kez yaratılır, aynı State tarafından dispose edilir. build içinde yaratma;
aynı düğümü iki kontrole verme. requestFocus isteğinden sonra odak bildirimi sonraki çerçevede gelebilir.
Özel kontrol yalnız kabul edilen ilk key-down'ı handled yapmalı; Tab gibi diğer olayları ignored bırakmalı.
Standart eylemde hazır düğmeyi tercih et; gerçek klavye ve yardımcı teknoloji deneyi ayrı kanıttır.
