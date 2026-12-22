# F10_M07 — Küçük uygulama çözümü

Başlangıç TextOverflow.clip kullanır. Bu tek satırı keser; kullanıcı başlığın sürdüğünü
üç noktayla göremez. Gereksinim TextOverflow.ellipsis'tir. lib/main.dart bu seçimi onarır;
tam başlık ve semanticsLabel korunur. Sadece maxLines1 yazmak ellipsis politikası değildir.

Alternatif tam metni sararak göstermektir; ancak bu alıştırmanın tek satırlık özet
sözleşmesini değiştirir. Tam içerik altta ayrı sunulur. Align gevşek kısıt sağlayıp
SizedBox240'ın gerçek genişlik olmasına izin verir; SizedBox üst sıkı kısıtı yenmez.

Bu dizinde flutter pub get --offline; flutter test; flutter analyze --no-pub --fatal-infos;
dart format --output=none --set-exit-if-changed lib test; flutter build web --no-pub
kalite kapılarıdır. Sonucu `flutter test` ile doğrula. Bağımsız ödevin çözümü verilmez.
