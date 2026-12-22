# F20_M03 — Çözüm

- A için etkin Release ayarındaki `CODE_SIGN_ENTITLEMENTS` yolunu bul. Ürünün HTTP istemcisi için giden bağlantı yetkisini ekle. Yeniden derleyip imzalı uygulamadaki yetkiyi ve kontrollü istek sonucunu kaydet. Gelen bağlantı veya JIT yetkisini sırf debug dosyasında bulunduğu için Release'e kopyalama.
- B için App Sandbox'ı etkinleştir. İmzalı çıktıda App Sandbox anahtarını ve çalışma sırasında açık olduğunu doğrula. Sonraki sıra mağaza imza ayarları, arşiv ve App Review sürecidir.
- C için dağıtım kanalı Developer ID Application imzası ve Hardened Runtime gerektirir. Ürün artefaktının doğrulanmış imzası, notary sonucu ve uygun teslim biçiminin ticket denetimi ayrı kayıtlardır.
- D için ticket denetimi ve gerçek dağıtım kopyasının temiz Mac açılış testi gerekir. Uygulama dışa doğru kontrollü bağlantı kurmalıdır.

Bağımsız görevde her kanal için aynı hedef uygulamayı, sürümü ve asgari macOS hedefini tanımla. Mac App Store planı App Sandbox ve mağaza incelemesini, doğrudan plan Developer ID ve notarization zincirini gösterir. Her iki planda sandbox'ı açık tutup `network.client` ile sınırlı ağ yetkisi isteyebilirsin. Başarısız uç nokta testi için beklenen arayüz durumunu önceden yaz. Mac yoksa gerçek imzayı, notarization ve çalışma zamanı testini beklemede bırak.
