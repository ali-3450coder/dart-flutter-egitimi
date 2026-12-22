# F05_M03 — Ayrı çözümler ve gerekçe

practice.dart küçük uygulamayı çözer: tryParse null verdiğinde Invalid('format') döner, geçerli 0 korunur. Valid yalnız değer, Invalid yalnız hata kodu taşır; bool + iki nullable alanın çelişkili durumlarına gerek kalmaz.

main.dart bağımsız ödev çözümüdür. QuantityException alanları reason ve isteğe bağlı value'dur; ham giriş metni saklanmaz. quantityOrThrow normal adedi döndürür, format/negative için kesin tür atar. quantityResult yalnız bu bilinen türü sonuç ailesine taşır; bütün Object'leri yakalayıp programlama kusurlarını olağan ret diye yutmaz. exhaustive switch iki varyantı ayrı ele alır.

Alternatif: quantityResult içine ayrıştırma/doğrulamayı doğrudan yazıp hata dalında QuantityFailure döndürmek. Mevcut throw API'sini kullanma gereği yoksa bu, normal retlerde fırlatma gerektirmez; dersin scoreResult örneği bu tasarımı gösterir. İki API'nin aynı doğrulamayı bağımsız sürdürmesi tutarsızlık riski yaratır; gerçek üründe bir ana uygulama ve gerekçeli adapter seç. Performans üstünlüğü ölçülmedi.

Kod alanı programatik ayrım içindir; toString yalnız tanı metnidir, ayrıştırılacak protokol değildir. Throw API'sinde beklenebilir ret yakalanmalı; typed result çağırana karar alanını gösterir, ancak Dart dönüş değerinin mutlaka kullanılmasını her çağrıda zorunlu kılmaz. Sonucu göz ardı etmek hâlâ mümkündür; kullanım incelemesi gerekir.

Kökten dart cozumler/F05_M03/main.dart 0 -> Adet: 0; x -> Ret: format; -1 -> Ret: negative. Ödevde üst limit yoktur; puan örneğinin 100 sınırını buraya taşımak yanlış olur.
