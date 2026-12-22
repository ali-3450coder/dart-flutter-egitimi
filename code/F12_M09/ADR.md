# ADR-009 — Tek bekleyen abonelik niyeti
Tarih: 2026-11-05. Durum: bu laboratuvar için kabul edildi.

## Bağlam ve ölçüt
Tek boolean özellik, hızlı yerel tepki; başarısız kayıtta önceki değeri koruma. Aynı anda çoklu düzenleme zorunlu değil. Repository constructor ile sağlanmalı, tamamlanma kontrollü sınanmalı.

## Karar
Immutable snapshot + saf Dart model + repository portu. Tek bekleyen işlem politikası (single-flight): pending sırasında yeni toggle reddedilir. Önce aday yayımlanır; başarılı save adayı onaylar, Exception önceki değere geri döner. Dispose sonrası tamamlanma yerel state değiştirmez. UI adaptörü gerekiyorsa F12'nin Provider/ChangeNotifier yaklaşımı korunur; bu laboratuvar yeni paket seçmez.

## Alternatif ve sonuç
Onayı beklemek rollback gerektirmez ama yerel anlık tepki vermez. Kuyruk veya latest-wins daha çok niyet taşır fakat sürümleme/çatışma politikası gerekir; eski yazmayı yerelde yok saymak sunucudaki yazmayı iptal etmez. Burada bunlara gerek yok.

## Domain katmanı
İki repository'den gelen veriyi birden çok modelde birleştiren karmaşık/tekrarlanan iş kuralı yok. Toggle'ı aynen başka sınıfa ileten use-case eklemiyoruz. Aynı uygunluk kuralı farklı modellerde tekrar eder veya bağımsız test edilmesi gereken çok kaynaklı akış oluşursa ortak kural/use-case düşünülür. Dosya sayısı başarı ölçütü değildir.

## Serialization ve codegen
Bir boolean sözleşme için açık fromJson/toJson seçildi. Generated serialization tekrarlanan eşleme kodunu üreten araçtır; örneğin json_serializable ve build_runner ek bağımlılık, yapılandırma, üretim adımı ve generated dosya yönetimi getirir. Üretici build_runner bir geliştirme bağımlılığıdır (dev dependency); çalışma zamanı uygulama bağımlılığıyla karıştırılmaz. Model annotation değişince üretim yeniden çalışır, tipik .g.dart çıktısı modelde part bağlantısıyla kullanılır. Üretilen dosyayı elle düzeltmek sonraki üretimde kaybolur. Ekip generated dosyayı sürümleyip sürümlemeyeceğini kararlaştırmalı; CI aynı kilitli araçlarla tekrar üretip farkı kontrol etmelidir. Araç sürümü değişikliği büyük generated diff ve inceleme yükü doğurabilir. Çok sayıda model/eşleme değişikliği bu maliyeti haklı kılabilir; tek alan burada haklı kılmaz. Generated kod iş kuralı, sunucu güveni veya round-trip testinin yerini tutmaz. Burada generator kurulmadı/koşturulmadı; hız ve üretim süresi ölçülmedi.

## Bedel, sınır ve yeniden değerlendirme
Pending sırasında niyet kaybolur; UI adaptörü kontrolü kapatıp beklemeyi görünür yapmalıdır. Yerel rollback gerçek sunucu transaction rollback'i değildir. Timeout sonrası sunucunun yazıp yazmadığı belirsiz olabilir; gerçek üründe reconciliation/idempotency sözleşmesi gerekir. Dispose I/O iptal etmez. Ödeme gibi geri alınması zor işlemlerde optimistic başarı gösterme kararı ayrıca incelenir.

Yeni ölçüt: eşzamanlı farklı öğe düzenlemesi, ortak karmaşık kural veya çok sayıda JSON modeli. O zaman bu kaydı silmek yerine yeni ADR ile değiştir; eski gerekçeyi ve etkilediği testleri bağla.

## Kanıt
checks.dart: başarıdan önce aday, immutable eski snapshot, pending tekrar engeli, başarı, rollback, retry, geç başarı/hata, dispose ve bozuk JSON. Gerçek ağ/DB/Flutter UI kanıtı değildir.
