# OAuth, OIDC ve PKCE

İlk öğretim [[F14_M07]]. · İlgili: [[Istemci_Sirlari_ve_Backend_Proxy]] (public istemcide sır olamayacağı ilkesinin backend proxy çözümüyle tamamlanması)

OAuth yetki devri çerçevesidir; OIDC OAuth üstünde standart kimlik katmanıdır. Access token kaynak sunucuya, ID token istemciye yöneliktir; birbirinin yerine kullanılamaz. Public native client içindeki ortak secret güvenilir istemci kimliği kanıtı sayılmaz.

PKCE S256 yeni her işlemde verifier üretip onun SHA256/base64url challenge'ını authorization isteğine bağlar; token isteği verifier getirir. Code tek başına ele geçirilince verifier yoksa değiştirilememelidir. state callback'i başlatılan işleme bağlar; nonce OIDC ID tokenını işleme bağlar. Nonce imza denetiminin yerini tutmaz.

ID token için güvenilir issuer, audience/azp, imza ve algoritma/anahtar güveni, expiry ve nonce gibi protokol koşulları doğrulanır; JWT payload decode etmek doğrulama değildir. Native browser/redirect yapılandırması ayrıca gerekir. [[F14_M06]] oturum ve refresh rotation ile bağlantılıdır. Bu dersin RFC lookup modeli gerçek PKCE/JWT kriptografi uygulaması değildir.
