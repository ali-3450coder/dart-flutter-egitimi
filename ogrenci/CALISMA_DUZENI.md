# Kendi çalışma kopyan

Ana sayfa: [[DART_FLUTTER_ANASAYFA]]. Kaynak dersler ve `exercises/` başlangıçları sabit örneklerdir. Değişikliklerini kendi `ogrenci/calisma/` klasöründe yap.

## Dosya gezginiyle hazırlama

1. proje içinde `ogrenci` klasörünü aç; yoksa `calisma` adlı alt klasör oluştur.
2. İlgili dersin `exercises/F00_M03` gibi **klasörünün tamamını** kopyala; `ogrenci/calisma` içine yapıştır. Sonuç `ogrenci/calisma/F00_M03` olur.
3. `main.dart` veya `lib/message.dart` değişikliklerini yalnız bu kopyada yap. `code/`, `exercises/` ve `cozumler/` altındaki referansları değiştirme.
4. Paket kopyalarken `.dart_tool`, `build`, `.git`, önbellekleri taşıma. Kaynak, pubspec ve lockfile dosyalarını koru. F00_M06 bunların görevini öğretir.
5. Kopyan önceden varsa üzerine yapıştırma. Önce kendi çalışmanı koru; yeni deneme için farklı adlı bir kardeş klasör kullan.

Komut yolları çalışma dizinine bağlıdır. Örneğin çalışma kopyan `ogrenci/calisma/F00_M03` olduğunda, PowerShell'de o klasöre geçip mevcut SDK ile `main.dart` çalıştırırsın. Ders gerekli tam komutu verir. Python öğrenmek bu kopyalama işleminin önkoşulu değildir.

## İlk kurulum — çevrimiçi çözümleme, sonra çevrimdışı tekrar

Dağıtımda hiçbir paketin bağımlılığı önceden çözülmemiştir (`.dart_tool` yok) — bu kasıtlıdır, paket sürümlerini dondurmamak için. Birçok ders ve yardımcı betik `--offline` bayrağıyla `pub get` çağırır; bu bayrak **mevcut pub cache'i kullan, ağa çıkma** demektir — cache boşsa veya ilgili paket orada yoksa çözümleme başarısız olur ve mesaj yanıltıcı görünebilir (bkz. `modules/F00_M06.md` paket/pubspec dersi).

Bu yüzden her yeni paket/modülle **ilk karşılaşmanda** sıra şöyledir:

1. Önce **çevrimiçi** çözümle: `flutter pub get` veya `dart pub get` (bayraksız — ağa çıkmasına izin ver). Bu, gerekli paketleri küresel pub cache'ine (`%LOCALAPPDATA%/Pub/Cache`) bir kez indirir.
2. Sonraki koşumlar artık `--offline` ile çalışabilir; aynı paketler küresel cache'te zaten var.

Hangi paketlerin indirildiğini ve hangi sürümde kilitlendiğini pub, `pubspec.lock` dosyasına yazar — bu dosya zaten dağıtımdadır; ilk çözümleme onu **değiştirmemeli**, yalnız karşılamalıdır (`--offline` sonrası `pubspec.lock` aynı kalır, farklıysa bir sürüm uyuşmazlığı var demektir).

F13–F14 fazlarındaki modüller bu genel kuralın **dışındadır**: her biri küresel cache'i değil kendi proje-yerel `.pub-cache`'ini kullanır — aşağıdaki "F13–F14 önkoşulu" bölümüne bak. `F13_M08` gibi hazırlık betiği (`prepare_cache.py`) olan modüllerde o betiği önce çalıştır; ders metni bunu açıkça belirtir.

Ağ bağlantın yoksa veya kısıtlıysa: yalnız o anda ihtiyacın OLAN modülün bağımlılıklarını çözmen yeterlidir — eğitimin tamamını önceden indirmen gerekmez.

## SDK yolu farklıysa

Derslerin ve doğrulama betiklerinin (`verify.py`, `check.py`, `flutter_check.py`, `dart_local.py` vb.) önce açık ortam değişkenine (`DART_BIN`, `FLUTTER_BIN`), yoksa PATH'teki `dart`/`flutter` komutuna bakar. SDK PATH'te değilse veya birden çok SDK arasından seçmek istiyorsan (örnek `D:/araclar/flutter`), ilgili PowerShell oturumunda şunu ayarla — global PATH veya sistem ayarı değişmez, yalnız o oturum etkilenir:

```powershell
$env:DART_BIN = 'D:/araclar/flutter/bin/cache/dart-sdk/bin/dart.exe'
$env:FLUTTER_BIN = 'D:/araclar/flutter/bin/flutter.bat'
```

Geçersiz bir yol verirsen yardımcı başka bir SDK'ya sessizce düşmez; betik açıklayıcı bir hatayla durur. `projeler/FieldLab` ve `projeler/SentinelDesk` aynı iki değişkeni (ve Python için `PYTHON_BIN`) kullanır.

## F13–F14 önkoşulu — tekrarlı indirme

F13–F14 fazlarındaki `dart_local.py` yardımcısı her modülde **kendi** proje-yerel `.pub-cache`'ini seçer (küresel pub cache'i bilerek kirletmez — bkz. `modules/F13_M08.md`). Bunun bedeli: aynı paket kümesi (örn. `sqlite3` ve bağımlılıkları, modül başına ~12 MB) **15 modülün her birinde ayrı ayrı** indirilir — toplam **~180 MB** (öğrenci `exercises`/`cozumler` kopyalarını da çalıştırırsa ~540 MB'a çıkar). Her modülde kesintisiz ağ bağlantısı gerekir; `F13_M08` gibi `--offline` bayrağı kullanan modüllerde önce `prepare_cache.py` (varsa) ile hazırlık yapılmalı — ders metni bunu belirtir. Bu izolasyon bilinçli bir tasarım tercihidir; küresel cache'ini silerek veya bu izolasyonu bozarak "hızlandırma" yapma.

## Kanıt ayrımı

Üretim kontrolleri sabit başlangıcı test eder. Kendi çıktını görevin kabul ölçütüyle karşılaştırırsın; değiştirilmemiş başlangıcın çıktısını vermen beklenmez. `ogrenci/calisma` sabit örneklerden ayrı tutulur. Buradaki kişisel not veya eksik kodun ders üretimini bozmaz. Öğrenci değerlendirmesi yine yalnız gerçek uygulama kanıtıyla yapılır.
