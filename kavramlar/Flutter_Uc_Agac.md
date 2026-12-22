# Widget, Element, RenderObject
İlk öğretim: [[F09_M04]]. · İlgili: [[Flutter_BuildContext_Kapsami]] (Element/ağaç konumu kavramının BuildContext sözleşmesine doğrudan temeli)

Widget değişmez yapılandırmadır. Element belirli ağaç
konumundaki kullanımı ve güncel yapılandırmayı taşır; uyumlu güncellemede korunabilir.
RenderObject layout/paint protokollerini yürütür. Her widget kendi render object'ini
üretmez: StatelessElement altındaki render object'e erişebilir. Getter sonucu
sahiplik/üretim kanıtı değildir. Key vermediğimiz aynı konum/tip örneğinde yeni
widget, aynı Element ve aynı RenderObject ile uygulanır. Farklı alt ağaç için
bütün render object kimliklerinin korunacağı sonucu çıkmaz.
