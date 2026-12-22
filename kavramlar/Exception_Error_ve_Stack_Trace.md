# Exception, Error ve stack trace

İlk öğretim: [[F05_M01]]. · İlgili: [[Try_Catch_Finally_ve_Rethrow]] (stack trace'in yakalanması ve yeniden fırlatılması, bu notun doğrudan devamıdır)

Exception beklenebilir başarısızlığı programın ele alabilmesi için sınıflandırır. Error programcının önleyebileceği sözleşme ihlalini veya ciddi çalışma hatasını temsil eder; günlük toparlanma yolu olarak seçilmez. Her ikisi de null olmayan nesnedir; Error, Exception alt türü değildir.

Nesneyi oluşturmak akışı kesmez. throw nesneyi fırlatır; normal dönüşün yerini hata yayılımı alır. Stack trace atılma noktasındaki çağrı zinciridir: #0 başlangıç, sonraki çerçeveler çağıranlar. Hata mesajı ne olduğunu, stack nerede ve hangi yoldan geldiğini anlatır. Yakalama ve yeniden fırlatma F05_M02 konusudur; bu sonraki dosya henüz üretilmediyse düz metin kimliği F05_M02 ile takip edilir.
