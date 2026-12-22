# F14_M07 model sınırı

Süreç içi, ağsız, dependency-free Dart. OAuth/OIDC sağlayıcısı değildir. Sabit client_id/redirect kaydı; kullanıcının sağlayıcıda doğrulanıp izin verdiği varsayılır. authorize yalnız kayıtlı redirect, S256 ve tek RFC challenge fixture'ını kabul eder. Code client/redirect/challenge ve 30 sanal saniyeye bağlıdır. exchangeFixture yanlış/bilinmeyen/süresi bitmiş/kullanılmış code, yanlış client/redirect veya tek sabit verifier dışındaki girdileri reddeder. Başarı bool'dur; token/JWT basılmaz veya üretilmez. Başarılı exchange code'u tüketir. Gerçek standart hata response'ları, önceki tokenı revoke etme ve çok süreç atomiklik kapsam dışıdır.

PendingLogin base redirect ve state ayrı argümanlarla çalışır; gerçek callback URL parsing, duplicate parametre, issuer/mix-up ve platform routing uygulamaz. Başarılı callback tek tüketimlidir. Her denemede yeniden rastgele state/verifier/nonce gerekir; örnekteki sabitler sır değildir ve üretime uygun değildir.

fixtureChallenge yalnız RFC7636 Appendix B sabit vektör eşlemesidir; SHA256 veya genel PKCE hesaplaması değildir. OIDC ID token doğrulaması yalnız derste kavramsal olarak öğretilir; imza doğrulaması yapılmış sayılmaz. Browser, gerçek authorization/token endpoint'i, TLS, mobil redirect, Android/iOS cihaz, F13 ileri ürün kapısı ve güvenlik denetimi kanıtı yoktur.
