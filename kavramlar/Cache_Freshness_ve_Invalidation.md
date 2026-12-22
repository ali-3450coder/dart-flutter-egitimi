# Cache freshness ve invalidation

İlk öğretim: [[F13_M05]]. · İlgili: [[Outbox_Idempotency_ve_Revision]] (salt-okuma cache politikasının outbox yazma niyetiyle karşıtlığı o modülün metninde açıkça kurulur)

Önkoşul: [[F13_M04]].

Cache yerelde tutulan kopyadır; var olması güncel olması değildir. Freshness politikası geçerlilik işareti, son başarılı doğrulama zamanı ve TTL ile belirlenir. Yaş TTL'ye eşitse bu derste stale sayılır. Negatif yaş saat geri gitmiş olabileceğinden fresh değildir.

Invalidation burada veriyi silmez; valid0 işareti sonraki read'i refetch'e yönlendirir. Beklenen remote unavailable durumunda eski değer stale etiketiyle sunulur; hatada veri/zaman damgası yenilenmez. Güvenlik iptali ve yetki geri alma için bu fallback uygun değildir. Bozuk remote ve yerel DB yazma hatası offline diye yutulmaz. Kalıcı DB yeniden açma kanıtı, uçak modu/gerçek cihaz ağı kanıtı değildir.
