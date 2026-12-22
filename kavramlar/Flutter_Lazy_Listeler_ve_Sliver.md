# Flutter — Lazy listeler ve sliver

İlk öğretim: [[F10_M05]]. · İlgili: [[Flutter_Theme_ve_Tasarim_Sistemi]] (yerleşim zincirinden görsel sunum zincirine geçiş)

Önkoşul: [[Flutter_Box_Constraints]], [[F10_M04]].
Viewport sonlu pencere, içerik toplamı ayrı ölçüdür. Builder görünür ve cache
kapsamı için gerektiğinde çocuk kurar; tam çağrı sayısı/performance garanti etmez.
itemCount50 indeks0..49 üretir. Grid delegate hücre geometrisini yönetir.
CustomScrollView sliver çocuklar ister; SliverToBoxAdapter tek box'ı bağlar,
SliverList/SliverGrid koleksiyonu delegate üzerinden tek akışta yerleştirir.
Sınırsız Column altında normal düşey viewport hata verir; gereksinime uygun sonlu
pencere veya sonlu parent'ta Expanded seçilir. shrinkWrap otomatik hız/onarma düğmesi değildir.
