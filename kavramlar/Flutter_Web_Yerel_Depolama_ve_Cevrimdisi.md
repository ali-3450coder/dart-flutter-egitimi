# Flutter Web’de yerel depolama ve çevrimdışı çalışma

İlk uygulama [[F18_M05]]. · İlgili: [[Cache_ETag_ve_Offline]] (service worker/localStorage çevrimdışı stratejisinin HTTP cache/ETag ilkesiyle aynı tazelik sorununu çözmesi)

- **localStorage** aynı origin’de çalışan web kodunun eriştiği senkron metin deposudur. Küçük, herkese açık veri için kullanılır. Büyük veya yapılandırılmış koleksiyonlar için IndexedDB, işlemleri asenkron yürütür ve kayıtların yapılandırılmış tutulmasını sağlar.
- **HTTP önbelleği** yanıtları sunucu direktiflerine göre tarayıcıda yeniden kullanır. `Cache-Control: no-store` HTTP önbelleğine kaydı engeller. Uygulamanın başlığı açıkça `localStorage`’a yazması ayrı bir işlemdir.
- **Service worker**, sayfadan ayrı çalışan ve kapsamındaki ağ isteklerini karşılayabilen bir web betiğidir. Bir kabuk dosyasını çevrimdışı sunmak için önceden alınmış yanıtları Cache Storage üzerinden kullanabilir. Kurulum, kapsam, sürüm değişimi ve temiz profil senaryoları ayrı doğrulanır.
- **Ağ öncelikli veri okuma** güncel yanıt için önce ağ isteği yapar. Başarılı yanıtta yerel kopyayı değiştirir, başarısız istekte önceki kopyayı okur. Etiket, kaynağı kullanıcıya görünür kılar.

Kaynaklar [Web Storage standardı](https://html.spec.whatwg.org/multipage/webstorage.html), [HTTP önbelleği standardı](https://www.rfc-editor.org/rfc/rfc9111.html) ve [Service Workers standardı](https://www.w3.org/TR/service-workers/).
