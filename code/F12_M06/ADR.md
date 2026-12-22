# ADR-F12-M06 — Ana durum aktarım aracı: Provider
Tarih: 2026-11-04. Durum: bu eğitim örneğinin teknik seçimi.

## Bağlam ve karar
F12_M02 ChangeNotifier, M03 InheritedWidget, M05 constructor DI öğretildi. İhtiyaç: küçük senkron özelliğin ortak state'ini alt widget'lara taşımak; nesne oluşturma/temizlemeyi görünür tutmak; dış servis veya üretilmiş kod eklememek. Karar: ana yaklaşım Provider + ChangeNotifier. Saf Dart repository/controller kurucuları DI almaya devam eder; BuildContext iş/veri katmanına taşınmaz. Her yeni ders için farklı state paketi eklenmez.

## Alternatifler
| Seçenek | Yaşam süresi | Test ve yeniden çizim | Maliyet / karar |
|---|---|---|---|
| Constructor + InheritedWidget | Oluşturan sahip dispose planlar | Constructor'a double; bağımlı alt ağaç bildirimi elle tasarlanır | Haricî paket yok; küçük yerel kullanımda uygun, tekrarlanan kapsam/abonelik kodu burada öğrenim yükü |
| Provider 6.1.5+1 | ChangeNotifierProvider create ürettiğini dispose eder; .value dış sahipliği korur | Model ayrı test; scope widget testi; Consumer/watch abone, read abone olmaz | Önceki ChangeNotifier bilgisi yeniden kullanılır; codegen yok; seçildi |
| flutter_riverpod 3.5.0 | Container/scope ve seçilen autoDispose politikası | Test container'ı ve override; watch/select bağımlılığı | Codegen opsiyonel; Ref/container/notifier kavramları ayrıca öğrenilir; **2026-12-01'de `code/F12_M06/selection_lab_riverpod/` ile gerçekten kuruldu ve test edildi (aşağıdaki güncelleme notuna bak), yine de ana ders akışı Provider kalır** |
| flutter_bloc 9.1.1 | BlocProvider create ürettiğini close eder; value kapatmaz | Cubit/Bloc ayrı test; BlocBuilder, selector/buildWhen | Cubit metot→state, Bloc event→state düzeni; codegen zorunlu değil; mevcut küçük model için ayrı modelleme maliyeti; hâlâ çalıştırılmadı |

Cubit doğrudan metotla, Bloc olay nesneleriyle durum geçişini ifade eder; ikisi aynı araç değildir. Riverpod'da autoDispose tüm yazım biçimlerinde aynı varsayılan sanılmaz: codegen biçiminde varsayılan açık, elle tanımda açıkça seçilir. Bloc hâlâ çalıştırılmadı; onun karşılaştırması resmî belge incelemesidir. Riverpod artık gerçek koşumla sınandı (bkz. güncelleme notu). Hiçbir aracın daha hızlı olduğu ölçülmedi.

## Güncelleme — 2026-12-01
Riverpod yalnız belge taramasıyla bırakılmadı: `code/F12_M06/selection_lab_riverpod/` gerçek bir Flutter paketi olarak kuruldu (`flutter_riverpod: 3.5.0`; `pub get` ağ erişimi ister). `SelectionNotifier`/`selectionProvider` E01/E02'deki `SelectionModel`/`ChangeNotifierProvider` ile BİREBİR aynı davranışı (0'dan başla, add artırır, reset sıfırdaysa no-op) uygular. Gerçek `flutter analyze` temiz, `flutter test` 8/8 GREEN (ekleme/sıfırlama, scope yeniden kurulduğunda eski durumun taşınmaması, autoDispose'un dinleyici kalmayınca/kalıcı dinleyici varken container temizleme farkı, daima-canlı provider'ın container açıkken durumu koruması, `ref.read`/`ref.watch` izleme farkı, ProviderScope eksikken kontrollü hata). Karar DEĞİŞMEDİ — bu senkron özellik için ana yaklaşım hâlâ Provider (mevcut bilgi yeniden kullanımı, ek kavram yükü yok); riverpod artık "ertelendi" değil "gerçekten denendi, ADR kararını değiştirmedi" durumunda. flutter_bloc hâlâ kurulup çalıştırılmadı.

## Sürüm, bakım, lisans ve platform kanıtı
Seçilen paket tam sürümle `provider: 6.1.5+1` sabitlendi; lock dolaylı bağımlılıkları sabitler. SDK: Flutter 3.47.5/Dart 3.13.4 (`flutter --version`); provider pubspec aralığı Dart>=2.12.0<4.0.0, Flutter>=1.16.0. Mevcut offline cache bu sürümü, nested ve collection bağımlılıklarını içerir; gerçek pubget/analiz/test/web derlemesi uyumluluğu ayrıca sınar.

Resmî pub.dev 2026-11-04 kontrolünde provider6.1.5+1 (2025-08-19), flutter_riverpod3.4.3, flutter_bloc9.1.1 kararlı sürümler olarak listelendi. Riverpod minimum Dart3.12; Bloc minimum Dart2.14 listesidir. Bu kontrol tarihinde ikisi de önbellekte bulunmadığı için çözülmedi/kurulmadı; **riverpod 2026-12-01'de gerçekten çözüldü/kuruldu (bkz. güncelleme notu), Bloc hâlâ kurulmadı**. Minimum Dart şartı bütün bağımlılık uyumluluğunu tek başına kanıtlamaz. Üçünün MIT lisansı var: dağıtımda lisans/telif bildirimleri korunmalıdır. Bu kayıt hukukî uygunluk veya güvenlik garantisi değildir.

Provider bakım değerlendirmesi: resmî repository, issue tracker, API belgeleri ve changelog mevcut; 6.1.5 düzeltmesi, 6.1.5+1 bağlantı güncellemesi kaydı görüldü. Sürüm yaşı tek başına terk edildiğinin veya güvenli olduğunun kanıtı değildir. Riverpod/Bloc yayınları ve resmî belgeleri mevcut; bakım ekibinin geleceği hakkında garanti verilmez. Güncellemede changelog, lisans ve bağımlılık ağacı yeniden incelenir; lock silinerek rastgele yükseltme yapılmaz.

Provider ve flutter_bloc pub.dev etiketleri Android/iOS/Linux/macOS/web/Windows içerir. Güncel flutter_riverpod3.4.3 sayfasında Android/iOS/Linux/macOS/Windows etiketleri görüldü; web etiketi görünmedi. Bu eksik etiket Riverpod'un web'de kesin çalışmadığı sonucunu vermez; bu modülde doğrulanmadı. Seçilen Provider yalnız web build + gerçek web UI ve Windows host tester ile kanıtlanır. Diğer platformlar yalnız paket metadatasıdır.

## Sonuç ve yeniden karar koşulu
Kazanç: bildirim ve yaşam süresi kodu tek scope'ta; model paket dışı kalır. Bedel: widget erişimi provider API'sine bağlı; eksik/yanlış scope çalışma zamanı hatası verir. Global erişim alışkanlığına dönüşmemesi için kapsam ortak tüketicilerin üstünde tutulur. Karmaşık async cache, ekip standardı, gözlemlenebilir olay modeli veya tekrarlayan yaşam süresi problemi gerçek gereksinim olursa karar yeniden değerlendirilir. F12_M07 async state, F12_M08 ölçüm, F12_M09 ADR tasarım pratiğini genişletir.

## Resmî kaynaklar (2026-11-04)
- [Provider paket/API](https://pub.dev/packages/provider), [pubspec/sürüm JSON](https://pub.dev/api/packages/provider), [changelog](https://pub.dev/packages/provider/changelog), [lisans](https://pub.dev/packages/provider/license).
- [ChangeNotifierProvider](https://pub.dev/documentation/provider/latest/provider/ChangeNotifierProvider-class.html), [Consumer](https://pub.dev/documentation/provider/latest/provider/Consumer-class.html).
- [Riverpod paket](https://pub.dev/packages/flutter_riverpod), [sürümler](https://pub.dev/packages/flutter_riverpod/versions), [test](https://riverpod.dev/docs/how_to/testing), [otomatik ömür](https://riverpod.dev/docs/concepts2/auto_dispose), [opsiyonel codegen](https://riverpod.dev/docs/concepts/about_code_generation), [select](https://riverpod.dev/docs/how_to/select).
- [Bloc paket](https://pub.dev/packages/flutter_bloc), [sürümler](https://pub.dev/packages/flutter_bloc/versions), [kapsam/close/selector](https://bloclibrary.dev/flutter-bloc-concepts/), [lisans](https://pub.dev/packages/flutter_bloc/license).
- [Flutter basit state rehberi](https://docs.flutter.dev/data-and-backend/state-mgmt/simple). Rehber seçimi destekler; evrensel zorunluluk oluşturmaz.
