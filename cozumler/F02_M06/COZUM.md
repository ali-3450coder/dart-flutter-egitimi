# F02_M06 küçük uygulama çözümü

main.dart içinde add sonucu doğrudan if koşuludur: ilk eklemede true, tekrar girişte false döner. Ayrı contains ardından add yapmak burada gereksizdir. Liste ziyaret sırasını ve tekrarları tutar; Set yalnız görülen üyeliğini tutar. Son uzunluk 3 olur. Alternatif Set.of(visits) benzersizleri üretir ama her ziyaretin yeni/tekrar kararını ayrı ayrı göstermez. Bağımsız ödevin çözümü burada yoktur.
