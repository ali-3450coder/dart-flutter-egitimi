# F07_M08 — Çözümsüz bütünleşik faz kabulü

[[CALISMA_DUZENI]] uyarınca `exercises/F07_M08` klasörünün tamamını dosya gezgininde `ogrenci/calisma/F07_M08` konumuna kopyala; mevcut çalışmanın üzerine yazma. main.dart doğru baseline'dır; hazır iyileştirme verilmez. contract.dart başlangıç sözleşmesini denetler; kendi ek testlerini yazman zorunludur. KANIT.md boş teslim iskeletidir.

Sözleşme: codes/amounts aynı uzunlukta en fazla50000 kayıt; code ve query0..255, amount0..100, en fazla50000 sorgu. Her query için eşleşen kayıtların amount toplamı, sorgu sırası ve tekrarları korunarak döner. Yoksa0. Girdiler değişmez. Boş girdi geçerli; farklı kayıt uzunluğunda ArgumentError, aralık/limit ihlalinde RangeError. Boş sorgu olsa da geçersiz kayıtlar reddedilir.

Görev: gerçek CPU profilinden aday seç → dar hipotez kur → doğruluğu göster → aynı temsili işte ham ölçümlerle sınırlandırılmış iyileştirme dene → kabul/ret kararını kanıtla savun. Tam yöntem ve kabul matrisi ders bölüm8'de. İyileştirme algoritması veya referans final kodu verilmez.

Öğrenci dizininde dart main.dart, dart contract.dart, dart analyze --fatal-infos . ve dart format --output=none --set-exit-if-changed . çalıştır. code/F07_M08/profile.dart ve benchmark.dart öğretilmiş LAB araçlarıdır; bunları kendi profil/ölçüm sürücülerine uyarla, reportTotals için kendi temsili girdini ve bağımsız beklentilerini kur. Lab profilini öğrenci kabul kanıtı diye sunma. Profil dosyaları kendi .dart_tool alanında olmalı; loopback servisi dış ağa açma. Yeni paket/kurulum gerekmez.
