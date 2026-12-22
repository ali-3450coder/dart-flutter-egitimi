# F09_M05 çözüm gerekçesi
Küçük uygulamada Scaffold.of girdisi ScopePage'in üst context'i yerine Builder'ın
innerContext'i olmalıdır. Değişken adını değiştirmek değil, ağaç konumunu seçmek
onarımı sağlar. Kapsam yokluğunu maybeOf ile gizlemek bu sözleşmenin çözümü değildir.
Bağımsız ödevde ScopePage.body, Builder yerine const ScopeBody() döndürür.
ScopeBody extends StatelessWidget ve kendi build(BuildContext context) metodunda
Scaffold.of(context) çağırır; hasAppBar ternary'si ve Center/Text aynı kalır.
ScopeBody Element'i Scaffold altında olduğundan yeni context doğru kapsamdadır.
Ayrı widget tekrar kullanılabilir; tek kısa yerel kullanım için Builder daha az
sınıf gerektirir. Var olan testler davranış/ancestor kapsamını doğrular; kaynak
üzerinden Builder'ın kaldırıldığını ayrıca denetlemek gerekir.
