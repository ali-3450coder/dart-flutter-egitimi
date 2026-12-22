# Kimlik, yetki ve oturum

İlk öğretim [[F14_M06]]. · İlgili: [[OAuth_OIDC_ve_PKCE]] (opak token/oturum modelinin standart yetki devri protokolüyle genişlemesi)

Authentication kimlik kanıtının doğrulanmasıdır; authorization doğrulanmış kimliğin belirli eylem ve kaynağa iznidir. Bearer token onu taşıyan kişiye temsil yetkisi veren değerdir; çalınırsa kimlik yerine kullanılabilir. Opaque token istemci için anlam taşımayan anahtardır; server state'i belirler. JWT olmak zorunda değildir.

Access token kaynak erişimi; refresh token yeni access üretimi içindir. Expiry süre bitimi, revocation süre dolmadan iptaldir. Rotation her yenilemede eski refresh'i tüketir. Reuse detection tüketilmiş token tekrarında family'nin güncel üyelerini iptal eder; üretim için atomik işlem gerekir. Logout yalnız istemci String'ini silmekle server tokenını iptal etmez.

401 geçerli kimlik sunulamaması,403 geçerli kimliğin kaynak yetkisinin olmamasıdır. Rol kontrolü nesne sahipliği kontrolünün yerine geçmez. RFC6750 insufficient_scope hatası scope modeline özgüdür; bu ders scope yerine sahiplik/rol403 kullanır. [[F14_M05]] taşıma, F14_M07 OAuth/OIDC/PKCE akışıyla devam eder.
