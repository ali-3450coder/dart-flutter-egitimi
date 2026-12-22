# Bağımsız görev — Fixture envanteri

İstek: “Yerel eğitim fixture klasöründeki dosya adlarını sayan, güvenli ve hızlı Inventory CLI istiyorum.” Araç ağ kullanmayacak, dosya içeriklerini açmayacak; tek dizin düzeyinde çalışacak. Üretilen adlar da güvenilmeyen veri sayılır. Bu görev LogScope'un exit kodlarını kopyalamak değildir.

Kendi `ENVANTER_SOZLESMESI.md` belgeni öğrenci kopyasında oluştur:

- En az 4 kimlikli gereksinim; her birinde tetikleyici, gözlenebilir sonuç, sınır ve bağımsız beklenen sonuçlu kabul örneği.
- CLI çağrı biçimi, izinli seçenekler, boş dizin/eksik yol/okuma yetkisi hatası, stdout/stderr ve exit tablosu. Birbirini dışlayan sonuçları ve önceliği tanımla.
- Korunan varlık, güvenilmeyen girdi, güven sınırı, en az 3 tehdit ve her tehdit için kontrol+negatif kabul senaryosu. Dosya adı içinde satır sonu ve klasör dışına bağlanan sembolik bağlantıyı değerlendir.
- Kapsam dışı davranışlar, ölçülebilir kaynak sınırı, deterministik sıralama ve iki gerekçeli karar. “Güvenli/hızlı” tek başına ölçüt değildir.
- Her tehdit→gereksinim→kabul örneği bağlantısı; çelişki varsa yazılı düzeltme.

Veri: boş klasör; `a.txt`, `çalışma.txt`; satır sonu içeren ad; erişilemeyen klasör; dışarı işaret eden bağlantı. Bunları gerçek sisteme kurmak gerekmez: tasarımda girdi ve beklenen davranışı tam belirt. Kendi bilgisayarındaki gizli dosyaları envantere katma. Teslim yalnız sözleşme ve kabul matrisi; çalışan ürün veya performans iddiası yok. Çözümü denemeden açma.
