# F11_M02 küçük uygulama çözümü

Önce [[F11_M02]] öğrenci kopyasında kaynak değiştirme testini dene. Bu paket yalnız küçük uygulama
çözümüdür; bağımsız Kitap taslağı görevinin çözümü değildir.
didUpdateWidget eski controller'dan observeEditing kaydını kaldırır, yeni controller'a aynı callback'i
kaydeder ve readSnapshot ile ilk görünümü okur. Sonra framework build çağırır; ek setState gerekmez.
Sadece initState/dispose kullanmak kaynak değişiminde eksiktir. Key değiştirip child'ı yeniden yaratmak
abonelik kusurunu gizler ve userChanges gibi State verisini sıfırlar; burada aynı child State korunur.
Child controller'ı dispose edemez; yaratmadığı nesnenin ömrünü bitirmek owner'ın tekrar kullanımını bozar.
Çalışma dizini cozumler/F11_M02: flutter pub get --offline, flutter test --no-pub.
Başlangıç RED, bu ayrı çözüm GREEN bekler; komutu kendin çalıştırıp sonucu kaydet.
