# Async await ve hata sahipliği

İlk öğretim: [[F06_M03]]. Önkoşul: [[Future_Zinciri_ve_Tamamlama]]. · İlgili: [[Future_Toplama_Timeout_ve_Idempotency]] (tekil await'in hata sahipliği, çoklu Future toplama/timeout senaryosunda da korunur)

async gövdenin dönüş/hatasını Future sonucuna bağlar. await çağıran gövdenin devamını askıya alır; isolate'ın tümünü durdurmaz, CPU işini paralelleştirmez. await kaynak hatasını bulunduğu noktada fırlatır: try/catch/finally bu noktayı kapsamalıdır.

Yalın Future iletiminde return yeterlidir. Yerel catch/temizlik isteniyorsa return await kullanımı işin bitişini o kapsama alır. Beklenmeyen ve return edilmeyen Future çağıranın bitiş sözleşmesinden kopar. unawaited yalnız bilinçli beklememe niyetidir; hatayı yutmaz. Arka plan işinin hata ve kapanış sahibi ayrı ayrı belirlenir. rethrow asıl stack bilgisini korur; finally hatası asıl hatayı örtebilir.
