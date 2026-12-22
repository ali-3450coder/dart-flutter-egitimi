# F04_M07 — Küçük uygulama çözümü

[[F04_M07]] · [[CALISMA_DUZENI]]

Override içinde super.render() üst sınıf uygulamasını çağırır; interpolation sonucu köşeli parantezle sarılır. Temel Message API'sinden render çağrılması gerçek MarkedMessage gövdesini seçer. Çıktı [Dart]. render() diye alıcısız kendi yöntemini çağırmak sonsuz özyineleme olurdu.

Alternatif: var olan Message nesnesini alan bir sarmalayıcı sınıf, aynı metni composition ile sarabilir. Bu durumda üst sınıf gövdesine bağlılık azalır ama kullanılan bileşenin paylaşımını yönetmek gerekir. Burada ödev kalıtım mekanizmasını ölçer; bağımsız composition görevinin çözümü verilmez.
