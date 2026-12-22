# FieldLab P2 kararları

## Gereksinimler

- R1. Kullanıcı çevrimdışıyken not, görev, deney sonucu ve yerel kanıt kaydı hazırlayabilir.
- R2. Kapatıp açınca kayıtlar korunur. Migration eski kaydı korur. Bozuk import mevcut veri üzerinde kısmi yazma bırakmaz. Export ve geri yükleme ayrı test edilir.
- R3. Dar ve geniş ekranda formun etiketleri, odak sırası ve klavye ile işlem koordineli çalışır.
- R4. Uzak senkronizasyon olduğunda çatışmada iki düzenleme korunur ve seçim görünür yapılır.

## UX akışı

Liste boşken ilk kayıt eylemi görünür. Düzenleme ekranı başlık ve tür ister. Kaydetme başarısızsa form metni korunur ve sorun alana yakın gösterilir. Kayıt tamamlandığında listeye dönülür. Çevrimdışı çalışma normal akıştır. Senkronizasyon durumu daha sonra ayrı gösterilir.

## Veri modeli

Planlanan Entry, id, title, body, kind, updatedAt ve revision taşır. Kind not, görev veya deney değerlerinden biridir. Bir Evidence kaydı kendi kimliği ve sahibi Entry kimliğine sahiptir. Yerel dosya başvurusu, içerik türü ve uzunluk kanıt kaydında tutulabilir. Bu ilk dilim yalnız id ve title kullanır.

## ADR 001 · Yerel kaynak ve depo arayüzü

Karar, kullanım kuralını saklama motorundan ayırmaktır. İlk dilimde bellek uygulaması sınırları çalıştırır. Sonraki dilimde çevrimdışı yaşam döngüsü ve ardından SQLite geçişi sınanır. Veriyi doğrudan ekrandan yazmak, saklama ve hata kararlarını arayüze dağıtırdı. Depo değişimi için sözleşme testleri korunur. Bellek uygulaması kalıcılık sağlamaz.

## Veri riski ve kanıt sırası

Aynı kimlikte sessiz üzerine yazma veri kaybına yol açabilir. İlk dilim yinelenen kimliği reddeder. Sonraki işlerde migration, import, yedek ve geri yükleme için sentetik verinin işlem öncesi ve sonrası eşitliği ölçülür. Paketleme ve erişilebilirlik için ayrı cihaz ve klavye gözlemleri kaydedilir.
