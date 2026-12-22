# Sınıf, nesne ve bileşim

İlk tam öğretim: [[F04_M01]]. Ön köprü: [[F03_M08]]. · İlgili: [[Kurucu_ve_Baslangic_Sirasi]] (nesnenin kurulma anı ve başlangıç sırası, sınıf/nesne temelinin doğrudan devamıdır)

Sınıf tür ve üye tanımıdır; nesne o tanıma göre kurulan tek bir değerdir. Alan veri saklar, yöntem alıcının verisiyle çalışır. İki ayrı kurucu çağrısı burada iki bağımsız sayaç kurar; bir değişkeni diğerine atamak nesneyi kopyalamaz.

final bağın yeniden atanmasını engeller; başvurulan nesnenin değişebilir alanlarını dondurmaz. identical nesne kimliğini sınar; == ise türün eşitlik davranışına bağlıdır. Counter == tanımlamadığından varsayılan kimlik eşitliğini kullanır.

Bileşim, bir nesneyi başka nesnenin alanında tutup işini onunla yapmaktır. Paylaşılan değişebilir bileşen değişirse bütün kullanıcıları güncel durumu görür. Sahiplik ve yaşam süresi ayrıca tasarlanır. Public alanlar yöntemin doğrulamasını aşmaya izin verebilir; yalnız yöntem içi guard tam kapsülleme değildir.

[[MOC_Dart]]
