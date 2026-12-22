# Constructor DI ve test doubles
İlk öğretim: [[F12_M05]]. · İlgili: [[Flutter_Provider_Secimi_ve_Scope_Sahipligi]] (bu modülün kendi "Bağlantı" alanında doğrudan referans verdiği sonraki modül)
DI ihtiyaç duyulan nesnenin dışarıdan verilmesidir; bu derste zorunlu constructor parametresiyle yapılır. Birleşim noktası somut nesne grafiğini kurar. Sözleşme tüketiciyi somut seçime bağlamaz; sahiplik/temizleme ayrıca planlanır.
Stub sabit cevap; fake basit çalışan davranış; spy çağrı kaydı sağlar. Bunlar gerçek ağ/DB doğrulamasının yerine geçmez. Her test kendi bağımlılığını kursun; global mutable nesne testleri birbirine bağlar.
Bağlantı: [[Flutter_UI_Repository_Service_Sorumlulugu]].
