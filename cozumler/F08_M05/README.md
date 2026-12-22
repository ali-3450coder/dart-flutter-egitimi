# F08_M05 — Paylaşılabilir profil özeti

Sabit exercises başlangıcına yazma. [[CALISMA_DUZENI]] uyarınca `exercises/F08_M05` klasörünün tamamını dosya gezgininde `ogrenci/calisma/F08_M05` konumuna kopyala; mevcut çalışmanın üzerine yazma. Mevcut kopya ezilmez.

## Yönlendirilmiş uygulama

Kopyada SINIRLAR.md yaz. LogScope için fixtures/good, fixtures/../outside, fixtures_evil/good, fixtures/link/good ve fixtures/link/../good yollarında lexical/link/IO denetimlerinin farkını çiz. Link kök içinde bir hedefi gösterse de neden reddedilir? normalize sonrasında güvenli görünen link/.. yolunu hangi kontrol yakalar? TOCTOU neden hâlâ kalır? Test kanıtıyla çizimini doğrula; link oluşturmaya host yetkisi yoksa bunu başarılı test sayma.

## Bağımsız görev

main.dart publicSummary işlevini tamamla. Girdi Map<String,String>; izinli anahtarlar tam nickname,city,email,token. Alanlar opsiyonel; bilinmeyen veya yanlış harf büyüklüğündeki anahtar `ArgumentError('unknown field')` üretir, ham alan/değer hata mesajına eklenmez. Dönüş yeni Map; yalnız mevcut nickname ve city, bu sabit sırayla. email ve token placeholder bile olmadan çıkarılır. Boş değerli nickname/city korunur, boş email/token yine çıkarılır. Girdi değiştirilemez, çıktı değişimi girdiye yansıyamaz. Örnek {token:DEMO,city:İzmir,nickname:Öğrenci} → {nickname:Öğrenci,city:İzmir}. Bu işlev email'i içerikten bulmaz; nickname alanına sır koyulmaması çağıranın şema sorumluluğudur. Gerçek kişisel veri kullanma.

Bu görev maskSensitiveFields'in kopyası değildir: tam placeholder yerine izinli kamusal alanlarla yeni görünüm kurulur. `containsKey` yokluk ile boş değeri ayırır; yeni Map oluşturmak alias'ı önler. Code içinde hazır çözüm yok.

Kopyada `dart check.dart`: başlangıç RED/exit1, tamamlanınca GREEN/exit0. `dart analyze --fatal-infos .` ve `dart format --output=none --set-exit-if-changed .` aynı kopyada çalışır. Kendi iki testini ekle: nickname içinde @ karakterinin otomatik sır tanıma sağlamaması; yalnız city verilen profilin doğru sırası. Teslim işlev/ek testler/SINIRLAR.md. Çözüm cozumler/F08_M05 altında; bağımsız denemeden açma. Üretim testleri öğrenci başarısını kaydetmez.

## Çözüm gerekçesi

Önce bütün anahtarlar doğrulanır; ardından kamusal liste sabit sırayla gezilir. Böylece giriş sırası ve özel alan sayısı çıktı alanlarını değiştirmez. containsKey boş stringi yok saymaz. Alternatif clone+remove mümkündür ama yeni özel alan eklendiğinde çıkarma unutulabilir; kamusal allowlist yeni özel alanı kendiliğinden dışarıda tutar.
