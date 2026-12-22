# Flutter Navigator stack

İlk öğretim: [[F11_M05]]. · İlgili: [[Flutter_Router_URI_Pages]] (imperative push/pop'tan declarative Router/Pages modeline geçiş)

Navigator Route yığınını yönetir. push<T> Future<T?> verir;
pop<T>(sonuç) üst route'u kapatıp bekleyen isteği tamamlar, sonuçsuz kapanış null verir.
BuildContext'in en yakın Navigator atası seçilir; üstteki context alttaki Navigator'ı göremez.
PopScope canPop geri politikasını önceden bildirir; callback denemeden sonra didPop/sonuç raporlar.
maybePop bool'u istek ele alındı demektir; veto durumunda true olduğu halde route açık kalır.
await sonrası State.mounted denetimi kaldırılmış State'e setState yapılmasını önler; işi iptal etmez.
AppBar geri düğmesi, browser geçmişi ve platform jestleri ayrı kanıt yollarıdır.
Nested navigation/restoration uygulama ve test kapsamı F11_M06'ya devredilmiştir; normal push
kalıcı saklama veya deep link çözümü değildir.
