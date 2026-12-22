# REST, WebSocket ve SSE

İlk öğretim: [[F14_M05]]. Önkoşul: [[F14_M04]]. · İlgili: [[Kimlik_Yetki_ve_Oturum]] (akış/bağlantı kanalının kimlik ve oturum sınırıyla tamamlanması)

REST bir kaynak/temsil ve kısıtlar mimarisidir; HTTP istek/yanıt mekanizması tek başına REST uygunluğu kanıtı değildir. WebSocket HTTP handshake sonrası çift yönlü mesaj kanalıdır. SSE HTTP yanıtında UTF-8 event framing ile server→client akışıdır; istemci komutları ayrı HTTP istekleridir.

TCP/HTTP chunk bir uygulama mesajı değildir. Stateful UTF-8 decoder karakter byte'larını; LineSplitter satır sonlarını; boş satıra dayalı SSE parser event sınırını birleştirir. WebSocket API String/binary mesaj verir; frame parçalama ayrıntısını gizler.

Reconnect yeni kanal açar. Kayıp kurtarma için server replay/snapshot; tekrarlar için kalıcı kimlik/idempotency; sıra için sequence ve boşluk politikası gerekir. Last-Event-ID bir istemci ilerleme bilgisidir, server saklama/teslim garantisi değildir. F14_M05 yalnız sonlu fixture ve bellekte last1..100 sözleşmesi sağlar; crash sonrası exactly-once veya Android ağ geçişi kanıtlamaz.
