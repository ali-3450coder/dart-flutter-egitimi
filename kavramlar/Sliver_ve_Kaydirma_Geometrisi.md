# Sliver ve kaydırma geometrisi

İlk uygulama [[F16_M03]]. · İlgili: [[Kare_Butcesi_ve_Jank]] (sliver kaydırma maliyetinin kare bütçesi ölçümüyle doğrulanması)

`CustomScrollView` başlık, liste ve kutu adaptörünü aynı viewport'ta yerleştirir. Sliver'ın boyama uzunluğu ile kaydırma ekseninde tükettiği uzunluk farklı olabilir.

`SliverAppBar.pinned` dar araç çubuğunu görünür tutar. `SliverList.builder` kayıtları görünüm ve hazırlık alanına göre kurar. `SliverToBoxAdapter` araya tek normal kutu katar. Uzak kaydın açılışta kurulmaması davranış kanıtıdır. Kare bütçesi ve bellek maliyetini profil ölçümü gösterir.
