# Bağımsız görev — Ayrı referans çözüm

Öğrenci kendi belgesini bitirmeden açmamalı. Tek doğru CLI tasarımı yok; tutarlılık ve gözlenebilirlik değerlendirilir.

Hedef `inventory --directory <path>`; seçenek bir kez zorunlu, yalnız `--help` ayrıca tek başına geçerli. Bilinmeyen/eksik/yinelenen seçenek kullanım hatası. Ağ/recursive tarama/içerik okuma/yazma kapsam dışı. Tek seviye normal dosyalar sayılır, alt dizin adları ayrıca listelenmez. En fazla1000 directory entry ve her ad en fazla255 Unicode scalar; eşik aşımı tam raporu iptal eder. İzinli kök proje fixtures dizini; kök ve bileşenlerde link yasak, karşılaşılan link IO hatası. Sabit fixture ağacı varsayımı TOCTOU garantisi vermediği için belgelenir.

| Gereksinim | Koşul ve sonuç | Kabul |
|---|---|---|
| I01 | Boş veya normal dizin → stdout compact JSON `count`, `names` sırasıyla, LF; exit0 | boş → `{"count":0,"names":[]}` |
| I02 | Adlar Unicode scalar sayısal sırasıyla case-sensitive karşılaştırılıp sıralanır; locale kullanılmaz | `çalışma.txt`,`a.txt` → a önce;2 tekrar aynı byte |
| I03 | Eksik/yetkisiz/dış yol/link/limit → stdout boş, stderr `IO` veya `LIMIT`, LF; exit3 | dış link → IO;1001 entry → LIMIT |
| I04 | Kullanım hatası dosya erişiminden önce; stdout boş, stderr `USAGE`, LF; exit2 | iki directory → USAGE; olmayan yol bile açılmaz |
| I05 | Ad U+0000..001F veya007F içerirse tüm rapor iptal; stdout boş, stderr `INVALID_NAME`, LF, exit1 | ad içinde LF → INVALID_NAME, ham ad çıkmaz |

Öncelik kullanım→tüm taramanın hata/limit ile kesilmesi→tamamlanmış taramada geçersiz ad→temiz rapor. Geçersiz ad görülünce bayrak tutulur, geçerli adlar1000 entry sınırında tutulabilir; sonraki IO hatası exit3 olur. stderr yalnız son kod; ham ad/yol ve stack yok. Help stdout sabit kullanım+LF, exit0. `names` geçerli adların JSON string biçimidir, shell komutuna dönüştürülmez; içerik okunmaz.

Tehditler: T1 dış link özel dosya adlarını sızdırır→I03 kök+link kontrolü→dış link negatif kabulü. T2 satır sonlu ad terminale sahte kayıt basar→I05 reddi→LF testi. T3 milyon entry belleği tüketir→I03 sabit sınır→1001 entry testi. Varlıklar özel adlar, çıktı doğruluğu ve RAM; güven sınırları argüman→filesystem→ad→çıktı. Yerel düşmanca süreç yarışlarına karşı mutlak izolasyon iddiası yoktur.

Karar1: newline'ı yalnız JSON escape etmek yerine ad politikasında ret; kullanım alanı eğitim fixture'ları olduğu için taşınabilir adlar tercih edilir, bazı yasal OS adları kapsam dışı kalır. Alternatif: JSON escaping+alıcı sözleşmesiyle izin verilebilir; terminalde ham ad basılmaması ayrıca şarttır. Karar2:1000 entry üstünde kısmi ad listesi yerine stdout boş; “envanter tamamlandı” yanlış anlaşılmaz. Alternatif kısmi model ayrıca complete alanı ve exit sözleşmesi gerektirir.

Kabul matrisi bu tasarımın referansıdır; henüz dosya tarayıcı kodu veya ölçülmüş hız sunulmaz. LogScope'un kısmi kayıt politikasını buraya zorla taşımak gerekmez: hata birimi ve kullanıcı amacı farklıdır.
