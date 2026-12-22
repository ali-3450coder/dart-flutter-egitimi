# Küçük uygulama çözümü

Önce ret kontrol edilir; böylece geçersiz miktar puanı değiştiremez. 1 ve 10 dahil sınırlar, 0 ve 11 ret sınırlarıdır. points += amount sadece kabul yolunda çalışır. bool sonuç ile durum değişimi ayrı denetlenir: yalnız true görmek doğru toplamı kanıtlamaz.

Alternatif: amount >= 1 && amount <= 10 koşulunda artırıp true dönmek, kalan yolda false dönmek aynı sözleşmeyi sağlar. public points alanı dışarıdan değiştirilebilir; bu çözüm kapsülleme garantisi vermez. F04_M04 bu sınırı ele alacak. Bağımsız Ticket ödevinin çözümü burada yoktur.
