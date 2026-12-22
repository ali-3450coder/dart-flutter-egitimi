# Değer, değişken ve atama

İlk öğretim: [[F01_M01]]. Harita: [[MOC_Dart]]. · İlgili: [[List_Indeks_ve_Degisebilirlik]] (sayı değerinin değişmezliği, değişebilir koleksiyon referansıyla karşıtlık oluşturur)

Değer, programın kullandığı veridir; `10` bir tam sayı değeridir. Literal, değerin kaynakta doğrudan yazımıdır. Değişken, bir değere başvuru tutan isimli bağdır. Tip, hangi değerlerin bu bağa atanabileceğini sınırlar. `int score = 10;` bildirim ve ilk değer atamasını birlikte yapar. `score = 25;` var olan değişkene yeni değer atar; `=` eşitlik sorusu değildir.

`int second = first;` o andaki sayıya başvuruyu second'a atar; iki değişkeni gelecekte eşit kalacak bir formüle bağlamaz. Sayılar değişmezdir: first'e başka sayı atamak önceki sayıyı değiştirmez. Bu sonucu değiştirilebilir koleksiyonlara genelleme; onlar ayrı konudur.

`int count;` yerel bildirimdir. Kullanımdan önce kesin değer atanmalıdır; burada otomatik 0 varsayılmaz. Geçerli örnek `initialize.dart`, hatalı karşılığı modülün hata laboratuvarındadır. Başlatılmamış yerel değer ile nullable tip ve null aynı konu değildir; null safety ayrıntıları fazın sonraki modüllerindedir.
