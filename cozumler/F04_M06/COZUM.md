# F04_M06 — Küçük uygulama çözümü

[[F04_M06]] · [[CALISMA_DUZENI]]

Önce trim yeni metin sonucunu verir, length o sonucun uzunluğunu okur. String değişmez olduğu için girdiyi yerinde değiştirme iddiası yoktur. Başlangıç 8, çözüm 4 basar. Boş ve yalnız boşluk metni 0 verir. Burada length UTF-16 kod birimi sayısıdır; kullanıcı tarafından görülen karakter sayacı değildir.

Measurer değişkeni yalnız sözleşmedeki measure üyesini kullanır. Alternatif: ara final text = input.trim() ile aynı adımları iki satırda yazmak; daha karmaşık bir temizleme zincirinde hata ayıklamayı kolaylaştırabilir. Callable genişletmesini öğrenci kendi kopyasında yapar; bağımsız ödevin çözümü burada yoktur.
