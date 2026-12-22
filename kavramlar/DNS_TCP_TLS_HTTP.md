# DNS, TCP, TLS ve HTTP

İlk öğretim: [[F14_M01]]. · İlgili: [[Web_CORS_CSP_ve_Cerez_Sinirlari]] (tarayıcı kaynaklı erişim politikasının TCP/TLS/HTTP katmanı üstüne eklenmesi)

DNS adı IP adresiyle ilişkilendirir; resolver sonucu hosts/cache üzerinden de gelebilir. TCP sıralı bayt akışı kurar; TLS bu akışı şifreler ve sertifika/hostname doğrulamasıyla sunucu kimliğini denetler. HTTP method, hedef, header ve body üzerinden uygulama mesajını; status üzerinden yanıt sonucunu ifade eder. Bu ders HTTP/1.1 native Dart örneğidir; HTTP/3 QUIC kullanır, evrensel olarak HTTP her zaman TCP demek yanlıştır.

404/500 alınması HTTP yanıtı geldiğini gösterir. DNS/bağlantı/TLS hatasında HTTP status bulunmayabilir. UTF-8 bayt kodlamasıdır; Content-Type gövdenin yorumlanmasını açıklar. CORS tarayıcıdaki origin erişim politikasıdır, API kimlik doğrulaması veya native istemci engeli değildir.

Yerel TLS testinde yalnız client SecurityContext güveni değişir. Sertifika doğrulamayı kapatmak çözüm değildir. Kanıt sınırı ve gerçek kaynaklar ders içindedir.
