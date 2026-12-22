# Karmaşıklık ve indeks maliyeti

İlk öğretim [[F07_M04]] · [[MOC_Dart]]. · İlgili: [[Kanita_Dayali_Teknik_Savunma]] (büyüme modeliyle seçilen aday, teknik savunma zincirinde ham ölçüme giden kanıt adımıdır)

Big O yeterince büyük girdide asimptotik üst sınırdır; saniye veya otomatik worst-case etiketi değildir. Hangi girdi boyutu, temel işlem ve durumun modellendiğini yaz.

n öğede q tarama en kötü O(nq); q=n ise O(n²). İyi dağılan hash ve sabit anahtar maliyetiyle Set/Map indeksi inşası beklenen O(n), q anahtar sorgusu beklenen O(q), ek indeks alanı O(n). Çakışma ve pahalı eşitlik/hash bu modeli kötüleştirebilir. API çağrı sayımı iç hash/probing adımlarının ölçümü değildir.

İzinleri indekslemek olay sırası/tekrarlarını koruyabilir; olayları Set'e çevirmek onları kaybeder. Tek sorguda kurulum maliyeti avantajı yok edebilir. Amortize, işlem dizisine yayılan maliyettir; ortalama girdi dağılımıyla aynı kavram değildir. Sonuç doğruluğu önce, profil/gerçek süre değerlendirmesi [[F07_M03]] yöntemiyle sonra gelir.
