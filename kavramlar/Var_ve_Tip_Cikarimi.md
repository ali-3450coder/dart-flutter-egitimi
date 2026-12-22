# Var ve tip çıkarımı

İlk öğretim [[F01_M05]], harita [[MOC_Dart]]. · İlgili: [[Nullable_ve_Late]] (var ile çıkarılan tip, nullable işaretleyici ? ile ayrı bir sözleşmedir)

`var count = 3;` bu yerel örnekte count için int tipini ilk ifadeden çıkarır. Sonradan başka int atanabilir; String veya double atanamaz. `var` türsüzlük veya her atamada yeniden tip seçimi değildir. `var title = 'Dart'` String, `var average = 5 / 2` double, karşılaştırmayla başlatma bool çıkarır.

`num measurement = 3;` ile `var measurement = 3;` aynı kabul alanı değildir: açık num daha sonra double kabul eder, var ile çıkarılan int etmez. Tipin açık yazımı niyeti ifade edebilir; var gereksiz tekrarı azaltabilir. Tip koruması, ilk atamanın iş açısından doğru olduğunu kanıtlamaz. İlk değersiz var ve dynamic bu örneklerin genellemesi değildir; ilgili sonraki modülde ayrıca ele alınır.
