# Küçük uygulama çözümü

İlk print'in `\n` kaçışı tek metin içinde iki satır üretir. `$name` ve `$completed` o andaki değerleri metne yerleştirir. `${completed + 1}` önce toplar, sonra sonucu metne yerleştirir. Raw literal ters bölü çizgilerini korur; dosya sistemi işlemi yapmaz.

Alternatif ilk iki alanı ayrı print çağrılarıyla yazdırmaktır; görünür satırlar aynı olur ama tek çok satırlı metin oluşturulmaz. `String + int` kullanmak otomatik metin dönüşümü sağlamaz; interpolation amaç için daha doğrudandır. Bağımsız ödevin hazır çözümü burada yoktur.
