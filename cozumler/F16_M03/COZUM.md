# F16_M03 yönlendirmeli uygulama çözümü

`lib/main.dart` içindeki `SliverAppBar.pinned` değeri true. Kaydırma başlığı daraltır. Araç çubuğu viewport'un başında kalır. Liste aynı `CustomScrollView` içinde ilerler.

Bu dizinde `flutter pub get --offline` ve `flutter test --no-pub --reporter=expanded` çalıştır. İlk kaydın görünümden çıkması ve başlığın isabet edilebilir kalması aynı testte gözlemlenir. Ayrı bir Scaffold başlığı da sabit kalabilir. Genişleyip daralma burada sliver başlığıyla elde edilir.

İki bölümlü bağımsız ödevi kendi [[CALISMA_DUZENI|çalışma kopyanda]] geliştir.
