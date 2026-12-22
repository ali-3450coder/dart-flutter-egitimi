# F02_M07 küçük uygulama çözümü

main.dart E03'teki frekans mantığını ürün adlarına uygular. Anahtar yoksa [] null verir, ?? 0 bunu başlangıç sayacına çevirir. Ardından bir artırılıp aynı anahtara yazılır. entries ile anahtar/değer birlikte gösterilir. Sonuç Kalem: 2, Defter: 1, Silgi: 1 ve bulunmayan Boya için 0 olur.

Alternatif önce containsKey ile var/yok dalları kurmaktır; bu nullable olmayan sayaç değerleri için ?? daha kısa ve aynı anlamdadır. Nullable değerli Map'te null ile eksiklik ayrımı gerekiyorsa containsKey kullanılmalıdır. Bağımsız ödev çözümü burada yoktur.
