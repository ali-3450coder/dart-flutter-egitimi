# F14_M04 politika sözleşmesi

## Transport

RequestTask.start yalnız GET handle'ı elde ettikten sonra RequestTask döndürür. DNS/connect sırasında henüz request handle'ı yokken cancellation API sağlamaz. followRedirects=false;3xx otomatik izlenmez. Headers gelmeden request.abort(Cancelled) request.done/close Future'ını reddeder. Headers geldikten sonra request.abort etkisiz olabilir; body StreamIterator cancellation ve cancelled flag geç veri yayımlanmasını önler. Zaten tamamlanıp yayımlanmış sonucu geri alamaz. Client global close yalnız finally teardown'dadır; aynı client sonraki GET için kullanılabilir. Response saklama sınırı2048byte; body-limitte iterator finally cancel edilir.

Future.timeout beklemeyi sonlandırır, kaynak future'ı iptal etmez. Gerçek header timeout testi, server gate'inin isteği aldığını bildirmesinden sonra Duration.zero ile tetiklenir. Observer timeout testi sonra server gate'i açar ve late result'ın geldiğini doğrular. Deadline testi ayrıca request.cancel çağırır. Body testi server'ın ilk chunk'ı client'a ulaştığını bekledikten sonra iptal eder. Bunlar keyfi sleep'e dayanmaz. Server fixture marker'ının ilerlemesi, client iptalinin sunucudaki tamamlanmış yan etkiyi geri almadığını gösterir; veritabanı transaction/commit kanıtı değildir.

## Retry

- Yalnız GET kabul; POST daha ilk fetch'ten önce get_only ile reddedilir. Güvenli GET'in server sözleşmesine gerçekten uyması gerekir.
- Retry yalnız429/503; arbitrary SocketException/TLS/auth/400/500 otomatik retry yok.
- maxAttempts başlangıç dahil default3, izin1..4; budgetMs default5000, izin1..10000. Fetch'e kalan budget verilir; callback kendi transport deadline/abort'unu uygulamakla sorumludur. Policy kendi başına devam eden fetch'i durdurmaz.
- Monotonic elapsedMs total budget içindir; utcNow yalnız HTTP-date hesabıdır. Inject edilen elapsedMs geri gitmemeli, wait aynı zaman tabanını ilerletmelidir. Gerçek uygulamada Stopwatch ve gerçek scheduler adapter'ı gerekir; fixture fake wait ile kararları ölçer.
- Backoff100/200/400ms; deneme sayısı sınırı nedeniyle sınırsız artış yok.503 başlıksızsa backoff;429 başlıksızsa tekrar yok. Retry-After varsa en az max(backoff,server-delay) beklenir.
- Retry-After: en çok80kod birimi, trim; digits delta-seconds veya HttpDate.parse kabul ettiği HTTP-date. Negatif sayı/bozuk/sınır üstü ret. Geçmiş tarih delay0. En çok5000ms kabul; daha uzun sunucu isteği kısaltılıp erken retry yapılmaz, mevcut yanıt döner.
- Delay kalan budget'a eşit/üstüyse budget hatası; fetch sonucu budget anında/sonrasında gelirse success bile yayımlanmaz. MaxAttempts sonrası son429/503 döner. Exception'lar otomatik retry edilmez.
- Jitter/distributed coordination yok; üretim sürülerinde jitter ayrıca gerekir. Concurrency aynı anda çalışan sayı, request-rate zamandaki başlangıç sıklığıdır; sırayla çalışmak belirli RPS garantisi değildir.

## Pagination

Trusted ilk URI http/https, host dolu, path tam /pages; query(empty?dahil)/fragment(empty#dahil)/userinfo yok. maxPages default3, izin1..5. Page status200, tam items ve next anahtarlı object. En çok2öğe/page; her id1..1000int. next null bitiştir. String next boş veya200kod biriminden uzun olamaz.

Next relative veya absolute olabilir; ilk URI'ye göre resolve edilir. Aynı scheme/host/port ve /pages path gerekir, userinfo/fragment yok. Query tam tek cursor, tek değer, alfabet[az0-9],1..16uzunluk. Empty query, repeated cursor, başka key ve boş değer ret. Link fetch edilmeden kontrol edilir. URI tekrarında page_loop, maxPage aşımında max_pages, yinelenen id'de duplicate: sessiz dedupe veya kısmi sonuç yok. Çıktı yalnız tam başarıda immutable List<int> olur; en çok10id saklanabilir. Encoding alias'larının tamamını eşit sayma iddiası yok; maxPages ek son sınırdır.

Same-origin/path kontrolü tek başına SSRF/DNS rebinding çözümü değildir. Başlangıç URI'si uygulamanın güvenilir config'inden gelmelidir. followRedirects=false yönlendirmeyle origin denetimini aşmayı önler; bu derste yönlendirme endpoint testi yoktur, kaynakta policy seçimi vardır.

## Kanıt ayrımı

Saf deterministic testler fake clock/wait ile retry kararları, date hesapları, budget ve hatalı pagination sınırlarını doğrular. Loopback gerçek429, GET yeniden denemesi ve2sayfa doğrular; fake wait gerçek dünyada100ms geçtiğini kanıtlamaz. Abort/body testlerini kendi makinende çalıştırıp çıktısını kaydet. Public ağ/cihaz/server transaction rollback/genel rate limiter yok.
