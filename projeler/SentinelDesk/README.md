# Sentinel Desk — yerel P3 ürün dilimi

Bu dizinin varsayılan Flutter ekranı artık yalnız sayaç göstermez. Dart backend, Python/SQLite kalıcı kimlik ve olay deposu, izinli olay korelasyonu ve kaynak kimlikli yerel fake AI açıklaması birlikte çalışır. Gerçek hesap, AI sağlayıcısı veya dış ağ gerekmez. Kurulum ve elle kullanım: [TESLIM.md](TESLIM.md).

## Veri ve güven sınırı

- Yalnız `fixtures/ops.jsonl` ve `fixtures/other.jsonl` içindeki dört sabit sentetik LogScope kaydı aktarılır. Dosya yolları HTTP'den alınmaz; fixture SHA-256 değişirse aktarım reddedilir. Dart backend, LogScope'un (`code/F08_M06`) mühürlü `events.dart`/`failure.dart` doğrulayıcısının bu klasöre alınmış kendi kopyasını (`events.dart`, `failure.dart`) kullanır — bağımsız teslim klasörü dışarıya referans vermez.
- Kaynak kimliği fixture SHA-256'sına; olay kimliği fixture özeti, satır numarası ve kayıt baytlarına bağlıdır. Aynı fixture tekrar aktarılırsa olay sayısı değişmez. Kaynak kimliği orijinalliğin kriptografik imzası değildir.
- Ham mesajlar veritabanına yazılmadan önce sentetik eposta ve `token=`, `password=`, `secret=` değerleri maskelenir. Korelasyon, yalnız kimliğin takımında görülebilen aynı `service=api|worker` kayıtları arasındadır. Başka takımın olay kimliği veya açıklama kaynağı döndürülmez.
- Token `secrets.token_hex(32)` ile üretilir; SQLite yalnız SHA-256 özetini, rolü, takımı ve aktiflik durumunu saklar. `admin` sabit fixture aktarabilir; `analyst` kendi takımını inceleyip açıklama alabilir; `viewer` yalnız kendi olaylarını okur. `revoke` tokenı kalıcı iptal eder. Rol HTTP başlığıyla kullanıcı tarafından seçilemez.
- Token URL'ye, kaynak koduna, loga veya kalıcı Flutter depolamasına yazılmaz. Kullanıcı tokenı maskeli alana girer; çıkış alanı ve görünür eski sonuçları temizler. Tokena sahip yerel süreç o kimlik gibi davranabilir. Bu, OS dosya izinlerine ve güvenilir yerel kullanıcıya dayalı öğretim modelidir; üretim IAM, TLS veya kötü niyetli host koruması değildir.

## Fake AI ve hata davranışı

`GET /explanation` NDJSON akışıdır. `delta` bir ara parçadır; UI'da başarılı cevap sayılmaz. Son `complete` çerçevesi tek olmalı; kaynakları benzersiz, en çok dört ve o isteğin izinli olaylarında bulunmalıdır. Backend ve istemci bunu ayrı ayrı doğrular. Yerel fake AI yalnız olay/servis sayısını açıklar, neden kesinliği iddia etmez ve komut çalıştırmaz.

Eksik akış veya taşıma kesintisinde istemci en fazla bir ek salt-okuma denemesi yapar. Yetki, biçim, kaynak veya boyut ihlalinde kör tekrar yapmaz. Beş saniyelik mutlak süre bütün istekleri ve tekrarı kapsar. Olay cevabı 64 KiB, AI cevabı 16 KiB, AI çerçevesi 16 ve delta metni 256 karakterle sınırlıdır. `HttpClient` bütün sonuçlarda `finally` ile kapatılır. Backend kullanıcı gövdesi kabul etmez; gövdeli/chunked istek 4xx alır. Adapter süreci üç saniyeyle sınırlanır ve kapatılır.

## Mimari kararlar ve bakım

1. **Dart HTTP + SQLite adapter:** yeni web framework'ü/paket yok. Python süreç sınırı maliyeti ölçülür; bu model yüksek trafik hedeflemez. SQLite transaction, sabit parametrik SQL ve primary key aktarımı atomik/idempotent tutar.
2. **Rol ve takım depoda:** sahte `X-Demo-Role` eski laboratuvarı yeni ürünün kimliği sayılmaz. Uygulama tokenı yalnız bellekte tutar. Yerel veritabanı dosyasına yazabilen kişi güven sınırının içindedir.
3. **Sabit veri ve provider:** gerçek log toplama, dış AI/RPC, seed, ücretli servis ve dış gönderim yok. Kayıtların bu küçük sentetik sözleşmeden çıkarılması yeni güvenlik/mahremiyet incelemesi gerektirir.
4. **Kaynağa bağlı cevap:** gösterilen açıklama bütünlüğü ve izinli kaynak ilişkisi doğrulanır; yapay açıklamanın gerçek hayatta doğru neden olduğunu kanıtlamaz.

`product_check.py` mevcut `DART_BIN`, `FLUTTER_BIN`, `PYTHON_BIN` veya PATH'teki araçları kullanır; kurulum/yükseltme yapmaz. Öğrenci app kaynaklarını değiştirirken kendi çalışma kopyasını kullanmalıdır. Yeni modül üretim kaynağı ve öğrenci ilerlemesi değiştirilmez.

## Kabul ve bilinen sınırlar

Python testleri gerçek SQLite/token iptali/maskeleme/takım izolasyonunu; Flutter testleri gerçek Dart HTTP/SQLite/akış, kaynak uydurma, kesilme, byte/frame/deadline ve gövde reddini sınar. UI testi gerçek HTTP'den alınmış tamamlanmış sonucu widget sınırına verir; 320/1024 ekran, klavye odağı, hata/tekrar/çıkış ve token temizliğini kontrol eder. Flutter etiketli hedef, Android dokunma hedefi ve metin kontrastı yönergeleri de ölçülür. Bu, gerçek native runner E2E testi değildir. Performans testi on kimlikli olay isteğinin ham sürelerini raporlar; donanıma özel uydurma hız eşiği yoktur.

Bu kaynak tesliminde platform runner, kurucu veya imzalı release yoktur. Windows/Linux/macOS/iOS native ve fiziksel hedef kabulü, gerçek kullanıcı kullanılabilirliği ve desteklenen yamalı çalışma zamanında dağıtım kabulü ayrıdır. Uygulama lisansı hak sahibi tarafından seçilmemiştir. Global SDK'ya müdahale edilmez. Eski özet dilimi aşağıda korunmuştur; onun sentetik rolü yeni ürün kimliği yerine geçmez.

## Korunan eski sayaç laboratuvarı

`import_logscope.py` standart girdiden en çok 512 baytlık UTF-8 LogScope v1 özetini alır. Yalnız altı sayacı ve bunların belirlenebilir SHA-256 kimliğini SQLite'a yazar. Aynı sayaçları taşıyan ikinci özet aynı kayda eşlenir. Bu kimlik özet tekrarını önler. Aynı sayıları veren ayrı kaynakların kimliğini veya orijinalliğini göstermez. P1 özeti tekil olay içermediği için bu dilim de olay, ham satır, mesaj veya dosya yolu saklamaz.

CLI kullanımı, baytları üreticinin stdout'undan girdi olarak aktarır. Üretici normal Windows terminalinde exit 0 veya 1 verirse tam stdout'u aktar. Exit 1 bozuk satırlar olsa da tamamlanmış kısmi özeti, exit 2/3 özet aktarılmaması gerektiğini bildirir. Python subprocess kullanarak stdout ve stderr akışlarını ayrı tutmak için `test_import_logscope.py` örneğini izle.

`python -B projeler/SentinelDesk/test_import_logscope.py` gerçek Dart LogScope F08_M06 çıktısını dosya tabanlı veritabanına aktarır. Filtreli kısmi özet, aynı sayımın yinelenmesi, yeni SQLite bağlantısında kalıcılık, yanlış tür/yabancı alan/geçersiz UTF-8/limit/uyuşmayan sayım ve hatada eski kaydın korunması Windows koşumunda geçti. Kurulu Dart ve Python 3.11 standart kütüphanesi kullanıldı. Kanıt gerçek Windows koşumundan alındı; kısıtlı ortamlar Dart'ın beklenen exit 1 kodunu değiştirebilir.

Bu eski özet dilimi olay korelasyonu veya kalıcı kimlik sağlamaz. Bunlar yukarıdaki yeni ürün yolundadır; paket kabulü ayrıca açıktır.

## Yerel HTTP okuma

`python -B projeler/SentinelDesk/serve_summaries.py DATABASE` sadece 127.0.0.1 üzerinde boş bir port açar ve adresi yazdırır. İstek yolu `GET /summaries/<64 küçük harfli SHA-256>`. `X-Demo-Role: reviewer` başlığı sentetik izin kontrolünü tetikler. Başlık çağıran tarafından seçilebilir ve gerçek kimlik doğrulaması sağlamaz. Başlık eksik, yinelenmiş veya rol farklıysa sabit 403 döner. Yetkili deney çağrısında geçersiz yol veya bilinmeyen özet 404, veri deposu hatası sabit 503 döndürür. SQLite salt okunur açılır. Yanıt yalnız altı sayacı taşır. Yanıtlar no-store, rutin istek logları kapalı.

`python -B -m unittest discover -s projeler/SentinelDesk` gerçek Windows üzerinde eski dilimin iki testini de içeren beş testi çalıştırır. HTTP testi kapatılan aktarma bağlantısının ardından kalıcı veriyi gerçek loopback üzerinden okur ve izin kontrolünü sınar. Gerçek kimlik servisi entegrasyonu açık.

## Flutter özet ekranı

`app/` içindeki Flutter istemcisine `SUMMARY_URL` derleme tanımıyla sunucunun yazdırdığı yerel adres ve özet yolu verilir. Örnek değer `http://127.0.0.1:PORT/summaries/KIMLIK`. Proje kaynak teslimi Flutter runner üretimini veya paketli Windows kabulünü kapsamaz. Native bir Flutter runner kullanıldığında tanım `--dart-define=SUMMARY_URL=...` ile verilir. İstemci yalnız 127.0.0.1 HTTP adresini kabul eder, yönlendirmeleri izlemez, isteğin tamamı için 5 saniye ve yanıt için 512 bayt sınırı uygular ve sayaçları yeniden doğrular. Hata durumunda ayrıntısız mesaj ve yeniden deneme düğmesi gösterir.

`app` dizininde `flutter pub get --offline`, `flutter analyze --no-pub --fatal-infos` ve `flutter test --no-pub --reporter=expanded`. Windows koşumunda eski Flutter HTTP istemcisi ayrı Python aktarıcı ve sunucu süreçleri üzerinden aynı uçta veritabanı yokken 503 aldı, aktarım ardından yeniden deneyip gerçek SQLite özetini okudu ve bilinmeyen kimliği reddetti. Ayrı widget testi genel hata, yeniden deneme ve sayaç görünümünü doğruladı. Bu eski testin sentetik rolü yeni ürünün token/SQLite kimliği yerine geçmez. Paketli hedef ve temiz cihaz kabulü açıktır.
