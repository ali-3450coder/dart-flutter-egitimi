# Timeout, iptal, retry ve cursor

İlk öğretim [[F14_M04]], önceki anlaşma [[F14_M03]]. · İlgili: [[REST_WebSocket_ve_SSE]] (tekli istek kontrolünün kalıcı bağlantı/akış senaryosuna taşınması)

Future.timeout yalnız gözlem future'ını sonlandırır; request.abort handle oluşmuş isteği headers gelmeden durdurabilir, response sonrası body stream'in ayrı sahibi vardır. Cancellation server rollback değildir; tamamlanmış sonuç geri çağrılamaz.

Retry sadece geçici status ve idempotent GET sözleşmesinde bounded maxAttempts/backoff/total budget ile seçilir. Retry-After delta-seconds veya HTTP-date; wall clock tarih, monotonic clock budget içindir. Concurrency ile request-rate aynı ölçü değildir.

Pagination cursor'unu next URI ile kör takip etme: same-origin/path/query/fragment/userinfo, loop/page/id sınırları birlikte gerekir. İlk URI güvenilir olmalı; redirect kapatmak DNS rebinding'i çözmez. Tam sözleşme code/F14_M04/CONTRACT.md içindedir. Fake wait gerçek geçen süre, local marker DB rollback ve native loopback cihaz kanıtı sayılmaz.
