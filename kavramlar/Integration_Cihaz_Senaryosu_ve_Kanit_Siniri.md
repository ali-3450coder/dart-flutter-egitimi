# Integration cihaz senaryosu ve kanıt sınırı

İlk öğretim: [[F15_M05]]. · İlgili: [[Semantics_Odak_Kontrast_ve_Ekran_Okuyucu]] (cihaz senaryosu kanıtının erişilebilirlik/semantics boyutuna genişlemesi)

Integration test uygulamanın bileşimini seçilen runtime'da çalıştırır. Dosya adı hedef kanıtlamaz; komut, hedef kimliği ve log birlikte gerekir. Android emülatörü Android runtime'dır; fiziksel telefon değildir. flutter-tester yalnız host test motorudur.

Determinism için fake servis kullanılabilir; o durumda gerçek ağ/platform channel test edildi denmez. Senaryo başlangıç, eylem, ara durum, sonuç ve hata toparlanmasını tanımlar. Aynı frame ikinci callback'e karşı senkron guard, UI disabled görünümünden önce koruma sağlar; sunucuda exactly-once garantisi vermez.

Kanıt zinciri: kaynak hash'i → hedef/OS → komut → exit/assertion → gerektiğinde ekran. Cihaz yokluğu BLOCKED; başka hedef başarısı veya N/A değildir. WidgetTester tap'i OS seviyesinde gerçek parmak/izin diyaloğu otomasyonu sayılmaz. Yaşam döngüsü ve process-death ayrı senaryolardır.
