# Adlı parametre ve varsayılan

İlk öğretim [[F03_M03]], önce [[Konumsal_Parametre_ve_Ozyineleme]]. · İlgili: [[Istege_Bagli_Konumsal_Parametre]] (adlı parametre/varsayılan, isteğe bağlı konumsal parametrenin tamamlayıcı sözleşmesidir)

Adlı parametreler bildirimde {} içinde, çağrıda ad: değer ile yazılır. required argümanın bulunmasını zorunlu kılar; null kabulünü türdeki ? belirler. Bunlar ayrı sözleşmelerdir.

Varsayılan değer derleme zamanı sabitidir ve yalnız giriş verilmediğinde kullanılır. Açık null nullable parametreye verilebilir; null varsayılanı etkinleştirmez. Parametre gövdesindeki ?? ise null değer için yedek seçer. Boş String null değildir. Varsayılanı olmayan isteğe bağlı nullable giriş, verilmediğinde null olur; bu biçimde eksik ile açık null gövdeden ayırt edilemez.
