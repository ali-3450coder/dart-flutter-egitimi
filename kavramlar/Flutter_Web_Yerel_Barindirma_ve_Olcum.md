# Flutter Web’de yerel barındırma ve ölçüm

İlk uygulama [[F18_M06]]. · İlgili: [[Flutter_Web_Derleme_Hedefi_ve_Renderer]] (barındırma ölçümünün js/wasm derleme hedefi seçimine bağlı olması)

- **Medya türü** yanıt gövdesinin biçimini HTTP `Content-Type` başlığıyla tanımlar. Wasm dosyasının türü `application/wasm` olmalıdır.
- **Navigation Timing** belgenin yükleme olayları ve aktarım ölçülerini sunar. **Resource Timing** betik, motor ve font gibi ek kaynakların zaman ve boyut ölçülerini sunar.
- **Soğuk bağlam ölçümü** boş site verisi ve kontrollü önbellek davranışı ile tekrar başlatmayı amaçlar. Yeni tarayıcı bağlamı işletim sisteminin ve çalışan tarayıcı sürecinin bütün performans durumunu sıfırlamaz.
- **Medyan** sıralanmış üç ölçümün ortasındaki değerdir. Küçük bir yerel örnek bunu değişkenliği görünür kılmak için kullanır. Ürün performansını hedef cihaz ve ağ üzerinde tekrar ölç.

[Navigation Timing standardı](https://w3c.github.io/navigation-timing/) · [Resource Timing standardı](https://w3c.github.io/resource-timing/) · [WebAssembly Web API](https://webassembly.github.io/spec/web-api/)
