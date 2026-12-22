# F15_M06 küçük uygulama çözümü

Artır fixedSize144×56 yapılır; Sayaç Text ve düğme foreground #111827, zemin white tutulur.32px hit yüksekliği48 gereksinimini karşılamıyordu; #bdbdbd/white normal metin kontrastı gerçek ölçümde1.88 idi. Testin eşiğini düşürmek yerine kaynağı düzeltiriz.

Bu dizinde flutter pub get --offline ve flutter test test/accessibility_test.dart --reporter=expanded çalıştır. Dört testin GREEN olması beklenir. Native ElevatedButton rol/focus/action sağlar; iç Semantics sadece label/value ekler. Fazladan custom gesture katmanı gerekmez.

Gerçek browser klavye ve TalkBack manuel senaryosu dersteki adımlarla ayrıca yapılır. Widget testi konuşmayı dinlemez. Bağımsız ödevin çözümü burada yoktur.
