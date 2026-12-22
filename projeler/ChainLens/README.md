# ChainLens

Yerel salt okunur zincir görünümü. Beklenen ağ, veri kökeni ve sentetik gözlem yaşı aynı ekranda görünür. Gecikmiş veri etiketlenir. Ağ uyuşmazlığı, RPC hatası ve zincirden düşen blok durumunda kayıt ayrıntıları gizlenir.

proje kökünde Dart 3.13.4 veya uyumlu SDK ile çalıştır.

```powershell
dart projeler/ChainLens/main.dart
```

Tarayıcıda http://127.0.0.1:8080 adresini aç. Üstteki senaryo bağlantıları beş durumu gösterir. Durdurmak için Ctrl+C kullan.

```powershell
dart analyze --fatal-infos projeler/ChainLens
dart format --output=none --set-exit-if-changed projeler/ChainLens
dart projeler/ChainLens/check.dart
```

Son komut Windows'ta gerçek loopback HTTP sunucusu açarak beş görünümü, beklenen ağı ve veri kökenini, 10 ve 11 saniye sınırını, geçersiz durumlarda ayrıntı gizlemeyi, özel alanın her durumda gizlenmesini ve POST reddini doğruladı. Uygulama F27_M06'nın mühürlü Dart okuyucusunun ve sentetik girdisinin bu klasöre alınmış kendi kopyasını (`reader.dart`, `fixture.json`) kullanır — bağımsız teslim klasörü dışarıya referans vermez. Uygulama yalnız loopback adresini dinler. Kurulum ve bağımsız kopyalama kabulü: [[projeler/ChainLens/TESLIM|TESLIM]].
