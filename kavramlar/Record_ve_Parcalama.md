# Records ve destructuring

İlk tam öğretim: [[F03_M07]]. · İlgili: [[Pattern_Eslesme_ve_Guard]] (record şekli, pattern eşleşmenin temel yapı taşı olarak kullandığı sözleşmedir)

## 5. Arka planda ne oldu?

Record türü yapısaldır: alan sayısı, konumsal alan türleri ve sırası, adlı alanların adları/türleri önemlidir. (int x, int y) türünde x/y yalnız açıklama adlarıdır; .$1/.$2 erişimi değişmez. ({int x, int y}) türünde x/y gerçek alan adlarıdır. typedef yeni kimlik değil tür takma adı oluşturur. Alanlarda setter (yeni değer yazma işlemi) yoktur. var record bağına yeniden atama yapılabilmesi alan yazma yetkisi vermez.

[[MOC_Dart]]
