# Canvas ve isabet testi

İlk uygulama [[F16_M02]]. · İlgili: [[Sliver_ve_Kaydirma_Geometrisi]] (yerel çizim geometrisinin viewport/kaydırma geometrisine genişlemesi)

`CustomPainter.paint` bir `Canvas` üzerinde çizim komutları verir. `hitTest` çizimle aynı yerel koordinatlarda hangi noktaların etkileşime katılacağını belirler. Çizim ve isabet koşulu aynı geometriyi paylaşırsa şekil taşındığında etkileşim de taşınır.

Dairenin merkezinden noktaya olan fark vektörünün kareli uzunluğunu yarıçapın karesiyle kıyasla. Çevreleyen kare, köşelerde daireden daha geniştir. Kutunun içindeki bir köşeyi denemek bu farkı doğrular.

`shouldRepaint` yeni çizicinin çizim verilerini eski çizicininkiyle karşılaştırır. Tıklama dağıtımı ve yeniden çizim ayrı işlemlerdir.
