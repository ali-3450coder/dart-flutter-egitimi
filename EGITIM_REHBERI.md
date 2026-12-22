# Eğitim klasörünü kullanma

Başlangıç: [[DART_FLUTTER_ANASAYFA]] · Sıra: [[OGRENME_HARITASI]].

- `modules/`: sıralı 220 Türkçe ders.
- `mufredat/`, `MOC/`, `kavramlar/`: fazlar, önkoşullar ve kavram haritaları.
- `code/`: çalışan referans örnekleri ve örneklerin kendi testleri.
- `exercises/`: sabit alıştırma başlangıçları; `cozumler/`: karşılaştırma çözümleri.
- `ogrenci/`: çalışma düzeni, değerlendirme ölçütleri ve kendi ilerlemen.
- `projeler/`: FieldLab, SentinelDesk ve ChainLens; LogScope kaynakları `code/F08_M06/` altında.
- `kaynaklar/`: resmî kaynaklar ve üçüncü taraf lisans metinleri.
- `yardimcilar/environment.py`: dersin kullandığı isteğe bağlı ortam gözlem yardımcısı.

## Çalışma düzeni

[[CALISMA_DUZENI]] ile alıştırmanın tamamını `ogrenci/calisma/<modül>` içine kopyala. Dosyaları kendi kopyanda düzenle; testleri ilgili örnek/projenin dizininde çalıştır. Paketli örneklerde `pubspec.yaml` ve `pubspec.lock` korunur. Önbellekler ve build çıktıları dağıtılmaz; gerekli paketler ilk kurulumda SDK araçlarıyla indirilir.

## Platform koşulları

Windows/Linux/macOS/iOS hedefleri kendi derleyici, işletim sistemi ve cihaz koşullarını gerektirir. Dersin bulunması hedef cihazda kabul testi yapıldığı anlamına gelmez. Mac/iOS için uygun Apple ortamı gerekir. Örnek testlerin geçmesi öğrenci başarısı değildir; ilerlemeni kendi çalışmanla kaydet.

F00–F15 çekirdeği (ort. ~2240 kelime/~5,6 kod bloğu) ile F16–F27 platform/uzmanlık fazları (ort. ~1320 kelime/~3,2 kod bloğu) farklı yoğunluktadır; ikinci grup daha çok platform araç zinciri ve mühendislik kararına odaklanır — ayrıntı: [[OGRENME_HARITASI]] "Sıra ve kapsam".

## Eğitim kopyası

Öğrenme için gereken kaynak, test, fixture ve platform proje dosyaları korunmuştur. Küresel SDK'lara veya diğer eğitim klasörlerine temizlik uygulanmaz.

## Lisans

Kod MIT (`LICENSE`), ders metinleri ve eğitim içeriği CC BY-SA 4.0 (`LICENSE-CONTENT.md`) lisansıyla dağıtılır; ayrıntı için kökteki `README.md`.
