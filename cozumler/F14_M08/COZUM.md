# F14_M08 — Proxy sahiplik kapısı

Başlangıç mayRead daima false döndürür; fail-closed biçimde sahibini de reddeder. Doğru gövde principal==owner eşitliğidir. İstek sahibi ile hedef kayıt sahibini karşılaştırır; Alice için Bob reddi korunur. Token kontrolü, route/method allowlist, input sınırı ve kota kaldırılmaz. Proxyye anahtarı bilen herkesin bütün raporları açması yanlış çözümdür.

Tam kaynaklar bu dizindedir. Gerçek veri tabanında owner URL'den güvenilir kimlik olarak alınmaz; kayıt sunucuda bulunup gerçek sahibi kontrol edilir. Bu fixture path son parçasını kayıt sahibi yerine kullanır. Alternatif paylaşım izin tablosudur; mevcut tek-sahip gereksinimi için ek yapı gerekmez. Bağımsız ret/kota ödevinin çözümü verilmez.
