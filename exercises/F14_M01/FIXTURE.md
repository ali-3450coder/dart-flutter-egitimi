# Yalnız test için TLS fixture

`test-key.pem` açık test anahtarıdır; hiçbir gerçek kimlik/üretim servisi için kullanılamaz. Cert kendi imzalı, SAN yalnız `DNS:localhost`; `127.0.0.1` IP SAN içermez. İşletim sistemi deposuna eklenmez. `SecurityContext(withTrustedRoots: false)` yalnız oluşturulan client için bu dosyayı güvenilir kılar.

Mevcut OpenSSL 3.6.3 ile 2026-11-05 üretildi; 3650 günlük geçerlilik, gerçek PKI işletimi örneği değildir. Süre dolduğunda test fixture yeniden üretilip tüm kanıt yenilenir. Üretim için bu süreyi/anahtarı örnek alma.

Üretim komutu (proje kökünden; yeniden üretmek mevcut kanıtı değiştirir):

```powershell
openssl req -x509 -newkey rsa:2048 -nodes -keyout code/F14_M01/test-key.pem -out code/F14_M01/test-cert.pem -days 3650 -subj /CN=localhost -addext subjectAltName=DNS:localhost -addext basicConstraints=critical,CA:TRUE
```

`req -x509` kendi imzalı X.509 cert, `-newkey rsa:2048` yeni test anahtarı, `-nodes` test private key dosyasını parolasız yazar; `-keyout/-out` dosya yolları, `-days` süre, `-subj` subject, `-addext` uzantı ekler. CN modern hostname kanıtının yerine geçmez: SAN eşleşmesi sınanır. Burada test root ve sunucu aynı cert'tir; gerçek CA/ara sertifika zinciri/iptal yönetimini kanıtlamaz. Sertifika güveni kimlik doğrulamasının bir parçasıdır; güven zinciri doğru olsa bile istek hostname'i de eşleşmelidir.

Doğrulanan PEM geçerliliği: notBefore=2026-11-05 06:21:38 UTC; notAfter=2036-11-02 06:21:38 UTC. Testin pozitif sonucu host saatinin bu aralıkta olmasını gerektirir.
