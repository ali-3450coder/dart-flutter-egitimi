# try, catch, finally ve rethrow

İlk öğretim: [[F05_M02]]; temel: [[F05_M01]]. · İlgili: [[Ozel_Exception_ve_Result]] (yakalanan hatanın özel Exception/Result modeline dönüştürülmesi, bu notun doğrudan devamıdır)

try izlenen gövdeyi, on tür filtresini, catch hata nesnesi ve isteğe bağlı StackTrace bağlamasını belirtir. İlk uyumlu handler seçilir; genel filtreyi önce koymak dar handler'ı gölgeler. Filtresiz catch'in e değişkeni Object'tir, Error ve ham String de yakalanabilir.

finally normal bitiş, return ve hata yollarında bloktan çıkarken çalışır. Temizlik yeni hata üretirse bekleyen hata veya dönüş yerine o hata dışarı çıkar. Bu dil mekanizması temizlik işinin başarılı olduğunu veya güç kesilmesinde çalışacağını garanti etmez.

rethrow yakalanan nesneyle özgün izi tekrar yayar. throw e aynı nesneyi yeni noktadan fırlatır; catch'in aldığı yeni iz bu noktadan başlar. Error.stackTrace gibi nesne alanıyla catch'in s parametresini karıştırma. Açıklamalı deney FormatException kullanır. Özel hata/sonuç modelleme sonraki konudur.
