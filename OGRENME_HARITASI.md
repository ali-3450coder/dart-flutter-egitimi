# Dart → Flutter öğrenme haritası

Giriş: [[DART_FLUTTER_ANASAYFA]] · İlerleme: [[ILERLEME]]

- [[F00|F00 — Başlangıç ve çalışma ortamı]]
- [[F01|F01 — Değerler tipler ve null safety]]
- [[F02|F02 — Kontrol akışı ve koleksiyonlar]]
- [[F03|F03 — Fonksiyonlar ve modern Dart desenleri]]
- [[F04|F04 — Nesne modeli ve API tasarımı]]
- [[F05|F05 — Hata dosya ve paket mühendisliği]]
- [[F06|F06 — Asenkronluk ve paralel çalışma]]
- [[F07|F07 — İleri Dart ve performans]]
- [[F08|F08 — Dart capstone LogScope]]
- [[F09|F09 — Flutter çalışma modeli]]
- [[F10|F10 — Yerleşim ve görsel tasarım]]
- [[F11|F11 — Etkileşim formlar ve gezinme]]
- [[F12|F12 — Durum yönetimi ve sürdürülebilir mimari]]
- [[F13|F13 — Kalıcı veri ve çevrimdışı çalışma]]
- [[F14|F14 — Ağ API ve kimlik doğrulama]]
- [[F15|F15 — Test erişilebilirlik ve sağlamlık]]
- [[F16|F16 — İleri arayüz ve performans]]
- [[F17|F17 — Android üretim mühendisliği]]
- [[F18|F18 — Web uygulaması ve dağıtım hazırlığı]]
- [[F19|F19 — Windows masaüstü ve güvenli kurulum]]
- [[F20|F20 — Linux macOS ve iOS]]
- [[F21|F21 — Güvenlik ve ağ yoğunlaştırması]]
- [[F22|F22 — AI entegrasyonu ve güvenlik]]
- [[F23|F23 — Blockchain ve kriptografi yoğunlaştırması]]
- [[F24|F24 — İleri backend ve dağıtık sistemler]]
- [[F25|F25 — Capstone FieldLab çevrimdışı mühendislik defteri]]
- [[F26|F26 — Capstone Sentinel Desk AI destekli olay inceleme]]
- [[F27|F27 — Capstone ChainLens ve mesleki kapanış]]

## Sıra ve kapsam

F00–F08 Dart; F09–F16 Flutter temeli ve ileri mekanikler; F17–F20 platformlar; F21–F24 alan yoğunlaştırmaları ve ileri backend; F25–F27 ürün projeleri. Bir fazın kabul ölçütlerini karşılamadan sonraki faza geçme.

**İçerik yoğunluğu.** F00–F15 kod yoğun çekirdektir: ders başına ortalama ~2240 kelime ve ~5,6 kod bloğu. F16–F27 platform, uzmanlık ve ürün fazlarıdır: ortalama ~1320 kelime ve ~3,2 kod bloğu. Bu fazların her dersinde en az iki çalışan örnek veya senaryo, gerçek koşumdan alınmış bir hata tanı tablosu ve ikincil bir mühendislik kararı bulunur. F19, F20 ve F21'in bir bölümü PowerShell, kabuk betiği veya Python envanteriyle çalışır; Dart kodu yerine araç zinciri ve karar odaklıdır. Gerçek platform kabulü kendi cihaz ve araç zincirini gerektirir.

**Python laboratuvarları ve Dart karşılıkları.** F21_M05/M06/M07, F24_M03/M07 ve F25_M03 yerel laboratuvarlarını Python ile kurar; F21_M05'te yalnız bir JSON envanteri düzenlenir, diğerlerinde Python kaynağı düzenlenir. Bu altı etkinliğin her birinin yanında aynı kabul ölçütünü Dart ile uygulayan bir karşılık vardır (`check_inventory.dart`, `emit_events.dart`+`check_privacy.dart`, `before.dart`+`check_policy.dart`, `F24_M03/demo.dart`, `F24_M07/worker.dart`, `F25_M03/store.dart`+`main.dart`); ilgili derste "Dart karşılığı" olarak anlatılır. İkisinden birini seçebilirsin. F24_M07'nin SIGTERM kapanışı yalnız Linux'ta kanıtlanır; Windows farkı derste açıklanmıştır. F21_M03 saf Python laboratuvarıdır.

Uzmanlık bir unvan garantisi değildir; bağımsız tasarım, hata ayıklama, test, ölçüm ve proje teslimleriyle değerlendirilir.
