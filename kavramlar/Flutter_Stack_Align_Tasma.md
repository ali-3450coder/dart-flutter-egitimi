# Flutter — Stack, Align ve taşma

İlk öğretim: [[F10_M03]]. · İlgili: [[Flutter_Bosluk_ve_Bilesim]] (Stack/Align'ın üstüne kurulan sonraki katman: padding/margin bileşimi)

Önkoşul: [[Flutter_Box_Constraints]], [[F10_M02]].
Stack çocukları liste sırasıyla üst üste boyar; Positioned çocuk boyuta katkı
vermez. Align tek çocuğu kendi kutusunda, kullanılmayan alan üzerinden hizalar.
Positioned bir eksende en fazla iki boyut/kenar zorunluluğu alır.
Clip.hardEdge geometri taşmasını keser; Clip.none boyutu veya dokunma alanını
büyütmez. Layout, paint ve hit test ayrı kararlardır. Geometri widget testinde,
görünür kırpma gerçek web gözleminde doğrulanır.
