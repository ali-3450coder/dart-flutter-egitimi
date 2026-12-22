# F05_M02 — Ayrı çözüm ve gerekçe

practice.dart yönlendirilmiş uygulamanın çözümüdür: int.parse yalnız try içinde, FormatException için dar bir on, her iki yolda finally vardır. Hatalı metne sayı uydurulmaz. Başlangıçtaki Deneme bitti satırını finally içine taşımak, hata yolunda da görünmesini sağlar.

main.dart bağımsız ödev çözümüdür. total ayrıştırma ve negatif olmama sözleşmesini ayırır. service yalnız FormatException'ı gözler, rethrow ile aynı hatayı ve özgün izi dışarı bırakır; finally return veya hatadan önce çalışır. main beklenebilir biçim hatasını kullanıcı mesajına çevirir, s ile total'in izde kaldığını gösterir. e.runtimeType yakalanan nesnenin tür temsilidir; normal üründe ham iz ve hassas bilgi kullanıcıya açılmaz. ArgumentError beklenen biçim hatası değildir; yanlış negatif çağrı yutulmaz. Hata çıkışında her iki finally de çalışır fakat Tutar basılmaz.

Alternatif: log gerekmiyorsa service içindeki on bloğu kaldırılabilir; finally yine çalışır, hata doğal yayılır. Sırf yakalamış olmak için catch eklemek gerekmez. throw e, rethrow ile eşdeğer değildir; bu çözüm özgün izi korur. finally içinde yeni hata üretmek bekleyen sonucu değiştirebilir; temizlik politikasını açık seç.

Kökten dart cozumler/F05_M02/main.dart 0: servis sonu, Tutar: 0, arayüz sonu. x: servis gözlemi, servis sonu, Tam sayı gir, kaynak true, FormatException türü, arayüz sonu. -1: servis ve arayüz sonları, ardından yakalanmamış ArgumentError; exit 255. Çıktıyı `python -X utf8 -B code/F05_M02/verify.py behavior` ile doğrula.
