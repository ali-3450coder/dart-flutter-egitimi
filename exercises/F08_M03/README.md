# F08_M03 — Bağımsız stok olay akışı

Bu sabit başlangıcı değiştirme. [[CALISMA_DUZENI]] uyarınca `exercises/F08_M03` klasörünün tamamını dosya gezgininde `ogrenci/calisma/F08_M03` konumuna kopyala; mevcut çalışmanın üzerine yazma. Mevcut kopya ezilmez.

## Küçük uygulama

Kopyada `IZLEME.md` yaz. UTF8 ç=195/167 byte'larını iki chunk'a, CRLF13/10'u iki chunk'a ayırıp LogScope framer durumunu adım adım izle: buffer, pendingCR, completed ne olur? Neden chunk başına utf8.decode yanlış; neden LF'den sonra boş buffer EOF'ta yeni kayıt değildir? İki doğru sayım örneğinde accepted/matched farkını açıkla. Bu çizelgeyi dersteki gerçek test çıktısıyla doğrula.

## Bağımsız görev

main.dart summarize içini kendin uygula. Kaynak byte stream, çıktı `accepted`, `matched`, `total` anahtar sıralı Map<String,int>. Hazır LogScope işlevini import etmek veya bütün dosyayı toList/readAsString ile toplamak yasak; byte→satır→strict UTF8→schema→sayım zincirini kendi daha dar gramerinle kur.

- Her fiziksel satır JSON object; tam `label` ve `units` alanı. label string,1..20 Unicode scalar; U+0000..001F/007F ve eşsiz surrogate yasak. units yalnız int1..9 (1.0/null/bool geçersiz).
- Yalnız LF ayırıcı; ham CR (CRLF dahil) INVALID. Son nonempty satırın LF'si isteğe bağlı. Boş dosya geçerli; boş satır INVALID. Prefix BOM her satırda ENCODING; bozuk UTF8 ENCODING; JSON/schema/bareCR INVALID. Bu ödevin grameri LogScope CRLF kuralından bilinçli farklıdır.
- Satır payload en çok128 byte (LF hariç), dosya4096 byte (LF dahil), en çok100 fiziksel satır; buffer büyümeden LIMIT. Sınırlar aşılırsa hata; önce byte/limit denetimi, sonra decode/schema. Girdi stream'i byte0..255 parçalarıdır; chunk sınırı anlam taşımaz.
- label parametresi null ise tüm kayıtlar, değilse tam string eşitliği filtresi. accepted filtre öncesi; matched ve units toplamı total filtre sonrası. Hiç eşleşme yoksa accepted korunur,total0. Filtre string'i dosya değildir ve IO'ya erişmez.
- İlk kusurda dur; `throw const FormatException('INVALID')`, ENCODING veya LIMIT kullan. Ham veri exception mesajına konmaz. Kısmi başarı bu görevde yoktur. Örnek3 satır çay2/kalem3/çay4 ve labelçay → accepted3,matched2,total6.

Kopyada `dart check.dart`: başlangıç kontrollü RED/exit1, tamamlanınca GREEN/exit0. check.dart verilen örnekleri ve sınırları bağımsız beklentilerle doğrular. Kendi iki ek kontrolünü ekle: UTF8 çift byte sınırı ve total dosya limiti gibi. `dart analyze --fatal-infos .` ve format kontrolü kopyada çalışır. Teslim parser/stream işlevi, kendi testleri ve IZLEME.md; hazır testin beklentisini değiştirme.

Çözüm ayrı cozumler/F08_M03 altındadır; bağımsız denemeden açma. Üretim referansının doğrulanması öğrencinin çalışmasını otomatik geçmiş saymaz.
