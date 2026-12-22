# F10 — Çözümsüz faz kabulü: kaynak kütüphanesi

F10 dersleri önkoşuldur. Sabit exercises'a yazma; öğrenci kopyasında ayrı faz_kabul
uygulaması oluştur ve küçük uygulama kanıtını koru. Yeni harici paket gerekmez.
Veri: id0..39 olan40 kaynak; başlık Kaynak0..Kaynak39; id7 için en az100 karakterlik
Türkçe başlık. Veriler yerel; ağ servisi gerekmez.

## Ürün
Yerel görsel ve başlığın üzerine konumlanan durum etiketi olan üst bölüm kur;
Stack/Align seçimini açıkla. Görsel boyutu/fit/hata politikası ve semantic etiketi belli
olsun. Yerel Roboto kaynağını lisansıyla koru; uzun başlığın tam içeriğine erişim sağla.
Light/dark seçimi ortak tema/token kararlarını izlesin; yerel temanın kapsamını açıkla.

Dar alanda filtre/özet bölmesi kaynakların üstünde, yeterli yerel genişlikte yanında
olsun. İki bölmenin asgari genişliğini içerikle gerekçelendir; breakpoint'i kendin hesapla.
Pencere genişliğini yerel panel yerine kullanma. Sonlu viewport içinde lazy liste/grid
geçişi kur; her görünümde son id39'a ulaş. Ortak başlık ve koleksiyonu tek kaydırma
akışında CustomScrollView/sliver ile birleştir; box/sliver sınırını doğru kur.
Tam builder çağrı sayısı/FPS iddiası gerekmez. Her kaynağı seçme eylemi touch/tıklama
ve odaklı klavyeyle erişilsin; seçilen id görünür olsun. Hover yalnız ek geri bildirim;
zorunlu erişim yolu değil. SafeArea ile sistem payını, Padding ile tasarım boşluğunu ayır.

## Hata ve kabul ölçütleri
- Pencere1000/yerel300 fixture doğru tek bölme seçer.
- Sınırsız viewport hatasını izole testte göster ve sonlu kısıtla onar; koleksiyonu baştan
  kuran büyük Column'a dönerek lazy gereksinimini kaldırma.
- Bozuk görsel yedek üretir, alanı korunur; yanlış yerel tema context'i testle saptanıp onarılır.
- 1000×700/400×700/320×700; sistem ve2x ölçek; LTR/RTL fixture'larında framework overflow
  yoktur. Gereken içeriğe kaydırmayla ulaşılır; ölçeği kapatmak onarım değildir.
- Eylem hedef yüksekliği en az48; semantic button rolü, anlaşılır label ve tap eylemi var.
  Gerçek web Tab/Enter ve mouse kaydı ile tester touch sonucu ayrı tutulur.
- Son id39 liste/grid'de erişilir; tema/yerleşim değişince seçilen id korunur.
- Offline pub get, test, analyze --fatal-infos, format denetimi ve web build exit0.

## Teslim
KARAR.md: kısıt ağacı, breakpoint hesabı, tema/token, font/lisans, görsel fit/hata,
lazy/sliver, ölçek/yön/girdi gerekçeleri. KANIT.md: her komut/cwd/exit, ölçülen davranış,
gerçek UI adımı/görseli ve doğrulanmayan platformlar. Hata→onarım→yeniden test zincirini ekle.
Çözüm verilmez. Üretim raporu öğrenci başarısı değildir; gerçek teslim değerlendirilmeden
faz kabul edilmiş sayılmaz. Öğrenci durumu değerlendirilmemiş kalır.
