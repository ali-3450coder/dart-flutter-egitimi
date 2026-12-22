# Değer eşitliği ve immutable model

İlk öğretim: [[F04_M10]]. Kimlik/runtimeType: [[F04_M01]]. noSuchMethod/Invocation: [[F04_M07]]. · İlgili: [[Set_Uyelik_ve_Esitlik]] (hash/eşitlik sözleşmesinin koleksiyon anahtarı olarak kullanıldığı somut örnek)

== total, yansımalı, simetrik, geçişli ve durum değişmedikçe kararlı bir ilişki olmalıdır. Eşit değerler aynı hash üretmelidir; aynı hash eşitliği kanıtlamaz. Eşitliğin kullandığı alanlarla hash girdileri aynı sözleşmeyi taşımalıdır.

Object.hash sabit sayıdaki alanları, Object.hashAll sıralı iterable öğelerini birleştirir. Sayısal hash süreçler/platformlar arasında kalıcı kimlik değildir. toString okunabilir temsildir; güvenli serileştirme değildir.

Final başvuru mutable içeriği dondurmaz. List.unmodifiable dış listeyi korur; mutable elemanı derinden kopyalamaz. String/int gibi değişmez öğelerle değer modeli kurulabilir. Set/Map anahtarı içerideyken eşitlik/hash durumunu değiştirme; önce çıkar, değiştir, yeniden ekle veya değişmez anahtar üret.

Aritmetik operator gövdeleri soldaki alıcı ve sağdaki tek parametreyle çalışır. Değişmez modelde yeni sonuç nesnesi döndürülür. Gerçek kaynak ve çıktı: code/F04_M10; ret tanılarını görmek için `python -X utf8 -B code/F04_M10/verify.py risk` çalıştır.
