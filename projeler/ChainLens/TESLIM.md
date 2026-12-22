# ChainLens kaynak teslimi

## Kurulum

Windows, kurulu Dart SDK 3.13.4 veya uyumlu sürüm gerekir. Üçüncü taraf paket bağımlılığı yoktur; `reader.dart` ve `fixture.json` bu klasörün kendi kopyasıdır (F27_M06'nın mühürlü kaynağından alınmıştır, dışarıya referans vermez). Gerçek blockchain ağı, cüzdan veya ücretli RPC servisi gerekmez.

- Bu dizini depo dışına kopyaladığında da aynen çalışır: `dart analyze --fatal-infos .`, `dart format --output=none --set-exit-if-changed .`, `dart check.dart`.
- `dart main.dart` yerel loopback sunucusunu açar; tarayıcıda `http://127.0.0.1:<port>` adresini aç.

## Kanıt matrisi

`check.dart` beş senaryoyu (fresh, stale, reorg, wrong-chain, rpc-error) gerçek HTTP istemcisiyle sınar: beklenen ağ ve veri kökeni etiketi, 10/11 sentetik saniye sınırı, geçersiz durumlarda ayrıntı gizleme, özel alanın (`sentetik-ic`) her durumda gizlenmesi, POST isteğinin 404 ile reddi.

## Bakım ve bağımlılıklar

Yalnız `dart:core`, `dart:convert`, `dart:io` kullanılır; pubspec'te bağımlılık yoktur, SDK sürüm kısıtı dışında kilitlenecek paket yok. Uygulama salt okunur; herhangi bir cüzdana veya işleme imza/gönderi yapmaz. Sahte RPC fixture'ı (`fixture.json`) bu klasörün içindedir; gerçek ağ kimliği, reorg veya RPC hata sınırlarını sentetik olarak gösterir.
