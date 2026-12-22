# F10_M06 — Küçük uygulama çözümü

Sabit başlangıç themeMode:ThemeMode.light ile seçimi kilitler. dark State değişse bile
MaterialApp aynı temayı seçer. lib/main.dart içindeki seçim dark doğruysa ThemeMode.dark,
değilse ThemeMode.light olmalıdır. Diğer çözüm kaynakları başlangıçla aynıdır.
Etiketi zorla Karanlık yapmak çözüm değildir; test gerçek ThemePage brightness'ını da ölçer.

Alternatif ThemeMode durum değişkeni tutmaktır; bu iki durumlu deneyde bool daha az karar
ister. Sistem seçimi gerekiyorsa üçüncü ThemeMode.system durumunu ayrıca tasarla; burada
sistem modu öğretilmiş fakat etkileşim görevinin gereksinimi değildir.

Bu dizinde flutter pub get --offline, flutter test, flutter analyze --no-pub --fatal-infos,
dart format --output=none --set-exit-if-changed lib test ve flutter build web --no-pub
koşumları kalite spec'indedir. Sonucu `flutter test` ile doğrula.
Bağımsız ödevin çözümü burada verilmez.
