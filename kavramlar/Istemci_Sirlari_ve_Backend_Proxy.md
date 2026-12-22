# İstemci sırları ve backend proxy

İlk öğretim [[F14_M08]]. · İlgili: [[Cache_ETag_ve_Offline]] (proxy sınırının güven sınırları zincirine cache/offline kararlarıyla eklenmesi)

Public config, servis uygulama credential'ı ve kullanıcı tokenı farklıdır. Dağıtılan client paketinde/env assetinde/builddefine değerinde kullanılabilen ortak secret için gizlilik garantisi kurulamaz. Obfuscation ve base64 bunu değiştirmez. OS secure storage yerelde saklanan veriyi farklı tehditlere karşı korur; [[F13_M07]] kapsamı global servis anahtarını dağıtılabilir istemcide sır yapmaz.

Backend proxy yalnız anahtarı taşıyan açık relay olmamalıdır. Sabit iş rotası/upstream/method, caller kimliği ve kaynak yetkisi, boyut/süre/kota sınırı gerekir. İstemci arbitrary URL veya server credential seçemez. Upstream response field allowlist ve güvenli hata/log politikası private veriyi geri taşımayı azaltır; yalnız anahtarın client paketinden çıkarılması yetki denetiminin yerine geçmez.

[[F14_M06]] caller oturumu, [[F14_M07]] public client ve PKCE ayrımı sağlar. Bu modülün yerel fixture credential'ı gerçek sır değildir; üretim SSRF/secret manager/TLS güvenliği doğrulanmış sayılmaz.
