# F11 faz kabulü — iki dilde randevu planlayıcı

Bu çözümsüz bağımsız tam uygulama görevidir. Üretim kabulü ve öğrenci başarısı ayrıdır: ders dosyasının varlığı veya üretim testleri öğrenciye başarı yazmaz. Yalnız `ogrenci/calisma/F11_M08` altında ayrı `faz_kabul/` projesi kur; sabit exercises ve önceki modülleri değiştirme. Ek state/router paketi zorunlu değildir; öğretilen framework mekanizmaları yeterlidir. Aşağıdaki sıra manifestin on becerisidir.

| Modül | Uygulamada gözlenebilir kabul |
|---|---|
| F11_M01 | Randevu ekleme callback'i ve ad/not alanları arasında focus geçişi çalışır; klavye/odak davranışı gösterilir. |
| F11_M02 | Ad/not TextEditingController sahipliği tek State'tedir; listener tek kez eklenir, kaldırılır ve controller dispose edilir. Ekrana tekrar giriş çift bildirim üretmez. |
| F11_M03 | Boş ad ve geçersiz veri kaydedilmez; açık alan hatası ve erişilebilir hata sunumu vardır. Düzeltme sonrası tek kayıt oluşur. |
| F11_M04 | Form taslağı yerel, onaylanmış kayıt listesi üst State'tedir. Çocuk callback ile sonucu yükseltir; iki yerde bağımsız liste tutulmaz. |
| F11_M05 | Liste→detay→geri geçişi yığınla tutarlıdır; iptal taslağı kayıt gibi göstermez. |
| F11_M06 | `/appointment/1` geçerli detay URI'sidir; bilinmeyen id, hatalı segment, boş query/fragment dahil istenmeyen bileşenler kontrollü hata verir. Tarayıcı geri/ileri ile görünüm uyumludur. URL'yi string kırpma yerine Uri ile doğrula. |
| F11_M09 | Detay alt akışında ayrı Navigator bulunur. Geri önce onun adımlarını tüketir; kökte üst yığına geçer. İki yığın durumu karışmaz. |
| F11_M10 | Öğretilen Router gezinme yapılandırması ve RestorableInt ile sayfa sayacı/adım durumu geri yüklenir; gerçek restartAndRestore testi vardır. Form controller restoration API kullanımı zorunlu değildir. Geçerli dış URL ile geri yüklenen durum çatışırsa URL önceliği açık ve testlidir. Restoration verisi kalıcı veritabanı gibi sunulmaz. |
| F11_M07 | Silme onay dialog'unda true/false/null ayrılır; sheet seçmeden kapanma güvenlidir; async kaydetmede başarı/hata SnackBar ile görünür. Çift giriş ve beklerken sayfadan ayrılma eski State'i güncellemez. Dialogun gerekli inherited context bağımlılığı gerçekten doğru ağaçtan gelir. |
| F11_M08 | tr/en ARB+gen-l10n, ad placeholder, 0/1/çok kayıt plural ve locale'e göre sabit tarih vardır. Dil değişiminde veri korunur; Türkçe harfler ve birleşik emoji bozulmaz; casing locale-aware sanılmaz. |

Girdiler: İpek ve Ece adları, boş ad, bir birleşik emoji içeren not, sabit 4 Kasım 2026 tarihi, 0/1/3 kayıt; geçerli/bozuk detay URI'leri. Bellek içi kayıt yeterlidir; bu faz backend/veritabanı şartı koymaz. Silme iptali/null veriyi korumalı; başarısız kaydetme başarı mesajı vermemeli.

Teslim: kendi kaynak ve testlerin, pubspec/lock/ARB/l10n.yaml/generated çıktılar, gereksinim→test eşlemesi ve gerçek UI adımları. `flutter analyze --fatal-infos`, `flutter test` ve biçim kontrolünü kaydet; generation'ı yeniden üretip fark olmadığını göster. Widget testi ile gerçek tarayıcı/cihaz kanıtını ayrı adlandır. Native process-death/deep-link veya cihaz klavyesi çalıştırılmadıysa bunu açıkça belirt. Öğretilen web davranışı için gerçek tıklamalar, geri/ileri ve URL girişleri gözlensin. Her satır doğrulanmadan fazı öğrenci açısından tamamlanmış sayma.

Tam çözüm verilmez. Takıldığında hangi satırın hangi girdide başarısız olduğunu ve hata metnini getir; yalnız o eksik beceriye dön.
