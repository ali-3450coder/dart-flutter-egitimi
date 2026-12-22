# CLI ayrıştırma ve katman sınırı

İlk öğretim: [[F08_M02]]. · İlgili: [[Flutter_UI_Repository_Service_Sorumlulugu]] (parser/application/adapter katmanlama ilkesi, Flutter'ın UI/repository/service sorumluluk ayrımında aynı mantıkla tekrarlanır)

Argüman ayrıştırma, String listesini gramer doğrulamasından geçirip anlamlı request nesnesine dönüştürür; dosyanın varlığını veya içeriğini doğrulamak başka iştir. Sözdizimi hatası iş/IO sınırından önce reddedilir.

Domain bu milestone'da analiz isteğinin verisidir; application akış sırasını, adapter stdio ve süreç çıkışını sahiplenir. Callback, IO işini küçük ve gözlemlenebilir bir sınırdan geçirmek için yeterlidir; framework zorunlu değildir. Spy testte bu sınırın çağrısını sayar; gerçek süreç testi stdout/stderr/exit sözleşmesini ayrıca doğrular.

Tek --help null döndürebilir; başka null anlamı eklenirse sonuç modeli yeniden düşünülmelidir. Eksik seçenek ile açık filtre yokluğu aynı şey değildir: zorunlu input null kaldıysa ret, isteğe bağlı level null kaldıysa tüm seviyeler. LogScope v1 kaynağı [[F08_M01]], bu milestone'un karar farkları `code/F08_M02/README.md` içindedir.
