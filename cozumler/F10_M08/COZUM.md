# F10_M08 — Küçük uygulama çözümü

Başlangıç window.width>=576 kullanır; geniş pencere içindeki320 panelde yanlış Row seçer.
Doğru kaynak LayoutBuilder callback'indeki constraints.maxWidth'tir.576 iki280 bölme+16
aralık bütçesidir; cihaz sınıfı değildir. lib/main.dart bu yerel kararı uygular.
Fixture pencere verisini320 yapmak veya assertion'ı silmek hatayı gizler.
Alternatif üstten açık yerel boyut aktarmaktır; burada LayoutBuilder daha doğrudandır.

Bu dizinde offline pub get; test; analyze --no-pub --fatal-infos;
format --output=none --set-exit-if-changed lib test; build web --no-pub kapıları vardır.
Sonucu `flutter test` ile doğrula. Bu yalnız küçük onarımın çözümüdür;
FAZ_KABUL.md uygulamasının tam çözümü verilmez ve öğrenci başarısı iddiası yoktur.
