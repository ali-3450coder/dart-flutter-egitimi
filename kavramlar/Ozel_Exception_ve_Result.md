# Özel Exception ve açık sonuç modeli

İlk öğretim: [[F05_M03]]; önkoşul [[F05_M02]]. · İlgili: [[Pattern_Eslesme_ve_Guard]] (sealed Result ailesinin tüketimi, exhaustive switch/pattern eşleşme kuralına dayanır)

Exception marker arayüzünü uygulayan sınıf, anlamlı hata türü ve alanlar sunar. toString tanı içindir; program kararını mesaj ayrıştırarak değil tür/alan üzerinden verir.

Throw modeli: normal sonuç döner; beklenebilir ret uygun türle atılır, sınırda yakalanır. Result modeli: sealed başarı/başarısızlık ailesi normal dönüşün parçasıdır. Success yalnız T, Rejected yalnız hata taşır; çelişkili bool + nullable alan kombinasyonları azalır. Örnekte T extends Object null başarıyı dışlar; evrensel zorunluluk değildir.

Exhaustive switch bütün varyantlara karar ister; dönüş değerinin kullanılması her çağrıda zorunlu değildir. Result bütün programlama hatalarını otomatik yakalamaz. Dar adapter yalnız tanınan özel Exception'ı sonuca dönüştürür; bilinmeyen Error yayılır. Aynı domain kuralını iki kez sürdürmek yerine ana API ve adapter gereğini bilinçli seç.
