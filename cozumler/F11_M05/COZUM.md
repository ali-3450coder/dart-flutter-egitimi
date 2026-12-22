# F11_M05 küçük uygulama çözümü

[[F11_M05]] başlangıcında seçim düğmesi sonuçsuz pop yapar. lib/main.dart çözümünde
Mavi String'i pop<String> sonucuna eklenir. Böylece başarı Seçilen: Mavi; geri/iptal null kalır.
İptal kolunu başarıya çevirmek hatayı gizler. message yalnız açan State'in verisidir; global alana
sonuç kopyalamak veya sayfayı yeniden kurmak gerekmez. Alternatif olarak constructor callback'i
kullanılabilir; fakat bu görevde sonuç route'un kapanışına aittir, push Future'u daha açık sözleşmedir.
Bu çözüm bağımsız Çalışma modu seçici ödevinin çözümü değildir.
Çalışma öğrenci kopyasında yapılır; test aynı navigation_test.dart ile GREEN bekler.
