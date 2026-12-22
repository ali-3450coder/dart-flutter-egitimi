# Future zinciri ve tamamlama

İlk öğretim: [[F06_M02]]. Önkoşul: [[Event_Loop_ve_Microtask]]. · İlgili: [[Async_Await_ve_Hata_Sahipligi]] (then/catchError zinciri, async/await'in hata sahipliğiyle eşdeğer bir sözleşmedir)

Future<T> tek başarı değeri veya hata ile tamamlanan sonuçtur. then<R> yeni Future<R> üretir; callback R veya Future<R> döndürebilir. Callback throw ederse yeni Future hatalı olur. Aynı then'in onError dalı onValue'nun attığı yeni hatayı yakalamaz; sonraki catchError yakalayabilir.

catchError T türünü korur; normal dönüş hatayı başarıya dönüştürür. test false ise özgün hata/stack aşağı geçer. whenComplete başarılıysa önceki sonuç korunur; action throw ederse veya döndürdüğü Future hatalıysa temizlik hatası öne çıkar. Handler hata tamamlanmadan kurulmalıdır.

Completer<T>, tüketilecek future ve complete/completeError yetkisini ayırır. Bu iki yöntem toplam en fazla bir kez çağrılır. isCompleted true olması dinleyicilerin çalıştığını kanıtlamaz. Tam ders, parametreler, negatif örnekler ve gerçek çıktılar F06_M02'dedir.
