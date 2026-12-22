# F05_M05 ayrı çözümler

practice.dart: Bozuk UTF-8'i allowMalformed:false ile çözer; FormatException durumunda Ret: bozuk UTF-8 yazar. Başlangıç byte'ları değiştirilmez; kayıplı görünüm yerine aktarım reddedilir.

main.dart: Dersin parseCsv/readProfile işlevlerini import eder. parseCsv syntax, importRow kayıt/başlık/kolon ve yaş metni, readProfile nihai alan tipi/aralığını doğrular. `rows.length != 2` kısa devreyle rows[0]/rows[1] taşmasını önler; kolon kontrolleri de erişimden önce gelir. Başlık birebir name/age olmalıdır. RegExp içindeki r ham String kaçış yorumunu kapatır; ^/$ tam eşleşme sınırı, (0|...) sıfır veya diğer sayıyı seçer, [1-9] ilk sıfırı yasaklar, [0-9]{0,2} sıfır ila iki ek basamaktır. hasMatch bu grameri sınar. Böylece int.parse çağrısından önce dar ondalık gramer kanıtlanır; nihai 150 sınırını readProfile denetler.

name özgün haliyle korunur. int.parse sonrası map jsonEncode ile JSON'a çevrilip şemaya verilir; bu öğretim için katmanları yeniden kullanır, üretimde gereksiz encode/decode yerine ortak tip doğrulayıcı tasarlanabilir. main önce importRow ile her şeyi doğrular, sonra newLab edinip JSON yazar ve geri okur; profile.json sabit addır. UTF-8 her iki yönde açıktır. finally removeLab yalnız bu koşumun kökünü temizler. Beklenen çıktı {"name":"Çağrı, 😀","age":21}. Kısmi yazma/atomik değişim garantisi yoktur.

verify.dart çözümün kabul ve retlerini ayrıca çağırır; bu örnek öğrenci ödevinin yapıldığına dair kanıt değildir.
