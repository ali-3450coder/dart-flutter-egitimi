# F14_M03 yerel API sözleşmesi — v1

Bu servis kalıcı kayıt oluşturmaz. Her istek bağımsız preview üretir; 201 yalnız laboratuvar sözleşmesidir. Gerçek POST oluşturma servisi için kalıcılık/kimlik/Location ayrıca tasarlanır. Public servis, kimlik doğrulama veya OpenAPI standardı uygulaması değildir.

## Başarı isteği

- POST `/notes?mode=preview`; query yalnız tek `mode=preview` içerir. Yinelenen mode veya başka anahtar ret.
- `x-api-version: 1`; bu bir secret/token değil sabit sürüm işaretidir.
- `Content-Type: application/json`; charset eksik veya utf-8 kabul edilir. Başka MIME/charset ret. UTF8 decode her zaman strict.
- Transfer encoding'den bağımsız body stream en çok1024byte; JSON M02 NoteDto sözleşmesi (id/title/price/note/tags). Bu modül model.dart içinde kapalı M02'nin sabit kopyasını kullanır. Unknown alan ret; duplicate raw JSON key ret garantisi yok.
-201 ve `application/json; charset=utf-8`, `x-api-version:1`; tek anahtarlı envelope `{"data":{...normalize edilmiş Note alanları...}}`. DTO/domain title/note/tag trim kuralları uygulanır, num temsil korunur.

## Ret sırası ve gözlenen tablo

Önce stream tamamen tüketilir/sınırlı biriktirilir; boyut hatası diğer kontrollerden önce gelir. Ardından path→method→query→version→content-type→UTF8→JSON→DTO. Aynı istekte birden çok sorun varsa bu sıra belirler.

| Koşul | Status | code / path | Ek başlık |
|---|---|---|---|
| body1025byte veya üstü |413|body_too_large / $|—|
| bilinmeyen path |404|not_found / $|—|
| bilinen path, POST dışı method |405|method_not_allowed / $|Allow: POST|
| eksik/yanlış/fazla/yinelenen query |400|invalid_query / $|—|
| eksik/yanlış sürüm işareti |400|invalid_version / $|—|
| yanlış MIME/charset |415|unsupported_media_type / $|—|
| bozuk UTF8 |400|invalid_utf8 / $|—|
| bozuk JSON |400|invalid_json / $|—|
| DTO kuralı ihlali |400|M02 sabit code / alan yolu|—|
| body stream2sn hareketsiz |408|body_idle_timeout / $|connection persistent=false|

Bütün hata yanıtları aynı JSON content-type/sürüm başlığıyla `{"error":{"code":"sabit_kod","path":"sabit_yol"}}` taşır. Raw path/query/body/header/exception metni geri yansıtılmaz.408 kolu kaynakta var; bu modülün sonlu gerçek ağ fixture'ı408'i ölçmez. Gecikme ve iptal davranışını F14_M04 ele alacak.

## İstemci kabulü ve kapsam

Başarı istemcisi201, JSON MIME ve sürüm1 ister; String JSON envelope tam tek `data` anahtarı taşımalı, sonra M02 DTO doğrulanır. `ApiFault(502,...)` burada istemcinin yerel sözleşme hatasıdır; sunucudan alınmış502 sanılmaz. Test istemcisi response body'yi en çok2048byte saklar ve strictUTF8 çözer. Hata yanıtlarını da tamamen tüketir ve status/code/path eşleşmesini sınar.

Bellekte en çok limit byte saklama, OS socket buffer/chunk belleği veya toplam transferi sınırlamak değildir. Limit aşıldığında kalan sonlu fixture body discard edilir;2sn stream timeout yalnız hareketsizliktir.20sn suite gözlem timeout'u future'ı iptal etmez; finally client/server kaynaklarını kapatır. Runner da süreci60sn ile sınırlar. Public sunucu için toplam süre/bant genişliği ve bağlantı sayısı gibi korumalar ayrıca gerekir. Header parser kötü biçimli HTTP'yi uygulamaya ulaşmadan reddedebilir; bütün bozuk TCP/HTTP dizilerini normalize eden gateway değildir.
