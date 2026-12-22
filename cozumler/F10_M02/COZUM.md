# Küçük onarımın çözümü

RowPanel içindeki Expanded flex değeri 1 yerine 2 olmalıdır. 300 genişlikte
sabit 60 çıkarılır, kalan 240 iki çocuğa 2:1 oranında tahsis edilir: 160 ve 80.
Expanded 160 genişliğini doldurur; Flexible loose altındaki 40 isteği 80 üst
sınırından küçük kalabilir. Artan 40 otomatik olarak Expanded'a aktarılmaz.
Flexible tight olunca yeşil çocuk kendisine ayrılan 80'i doldurur.
Alternatif olarak bütün 300'ü 1:2:1 oranında bölmek aynı sözleşme değildir:
sabit çocuğu da orana katmış olursun. Kabul sabit 60'ı korur.
Bağımsız ödevin çözümü burada bulunmaz.
