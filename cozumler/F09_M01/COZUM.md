# F09_M01 — Ayrı çözüm ve gerekçe

Küçük uygulamanın main.dart dosyası üç bilinen görevi Map ile eşler; ?? bilinmeyeni
unknown tutar. Alternatif if/else aynı sonucu verebilir, fakat sabit sözlükte Map
tekrar eden koşulları azaltır. Bunlar Flutter görev çağrıları değildir.

Bağımsız görev: A app (ürün hesabı); B framework (yerleşim); C engine (rasterization);
D embedder (OS bağlantısı); E os (izin). Gerekçe API adına değil yapılan işe dayanır.
'Dokununca olmadı' tek katmanı belirlemez. Örneğin olayın uygulama tarafına ulaşıp
ulaşmadığını ve aynı minimal örneğin hangi hedef/sürümde tekrarlandığını isteriz.
OS bağlantısı veya uygulama iş kuralı farklı araştırma noktaları olabilir; kesin
kusur kanıtı olmadan engine suçlanmaz.

Çizim: app kararı → framework düzen/sahne → engine piksel üretimi → embedder ile
platform yüzeyine bağlantı. Giriş: OS → embedder → engine/framework işleme → app
kararı. Bu zincirler zamanlama veya thread doğrulaması değildir. Alternatif anlatım
engine ve embedder arasındaki yüzey işbirliğini ayrıntılandırabilir; OS ile bağı
atlamaması yeterlidir. Başarılı model testi gerçek UI/platform izni sayılmaz.
