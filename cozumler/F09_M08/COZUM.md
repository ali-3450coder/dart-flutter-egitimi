# F09_M08 yönlendirilmiş uygulama çözümü

count += 0 eski sayıyı korur. count += 1, count = count + 1 ile aynı sayısal
sonucu verir; setState callback'i bunu değiştirip yeni build planlar. Testte
await tester.tap yalnız olayı yollar; await tester.pump planlanan kareyi üretir.
Beklentiyi Sayaç: 0 olarak değiştirmek hesabı onarmaz. count++ da bu kullanımda
alternatiftir; callback dönüş değeri kullanılmaz. Test, gözlenen arayüz sözleşmesini
ifade eder; private State'e bağlanmadan kullanıcı davranışını sınar.

Bağımsız sıfırlama ve faz kabul uygulamasının çözümü burada yoktur.
