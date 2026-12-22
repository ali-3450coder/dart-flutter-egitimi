# Konumsal parametre ve özyineleme

İlk tam öğretim: [[F03_M02]]. Önce [[Fonksiyon_Cagri_ve_Donus]]. · İlgili: [[Adli_Parametre_ve_Varsayilan]] (konumsal parametrenin adlı parametreyle tamamlayıcı sözleşmesi)

Parametre bildirimdeki giriş adı; argüman çağrıdaki gerçek değerdir. Zorunlu konumsal girişler sıralarıyla eşleşir. Sayı ve tür analizi yanlış eksik/fazla çağrıyı yakalar; aynı türden iki değerin yanlış sırası anlam hatası olarak kalabilir.

Özyineleme fonksiyonun kendisini çağırmasıdır. Durma durumu sonucu doğrudan verir; ilerleme adımı her çağrıda bu duruma yaklaşır. İkisinden biri eksikse sonlanma güvencesi yoktur. Durma durumu mevcut olsa da kabul edilen her girişten erişilebilir olmalıdır.

sumDown(3), 3 + sumDown(2) hesabını bekletir. En içteki sıfır döndükten sonra toplamlar dışa doğru çözülür. Büyük derinlik çağrı yığını riski taşır; düz tekrar için [[Dongu_ve_Sonlanma]] yaklaşımını tercih et. Parametreye başka değer atamak çağıranın değişkenini değiştirmez; aynı liste nesnesinde add yapmak çağırandan da görünür.
