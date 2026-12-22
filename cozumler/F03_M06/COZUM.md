# F03_M06 — Çözüm gerekçesi

Önce [[F03_M06]] ödevini kendi kopyanda dene. int Function(int) dış fonksiyonun döndürdüğü işlemin türüdür. initial başlangıç; total her fabrika çağrısına ait ayrı değişken. İç fonksiyon total bağını yakalar, her çağrıda verilen value kadar artırıp yeni toplamı döndürür. Negatif value çıkarmayı, sıfır değişmemeyi sağlar; ödev bunları geçerli kabul eder.

İki makeAccumulator çağrısı iki ayrı total oluşturur; aynı closure'a ikinci bir ad vermek ise aynı total durumunu paylaşır. Alternatif olarak bütün toplamları çağıranda yönetmek mümkündür. Closure, küçük bir durumu bir işlemle birlikte saklamak istediğinde uygundur; büyük ve çok davranışlı durumlar için sınıf tasarımı sonraki fazda ele alınır.
