# Factory, const ve yönlendirme

İlk tam öğretim: [[F04_M03]]. Önkoşul: [[F04_M02]]. · İlgili: [[Final_Const]] (const kurucunun kanonik nesne davranışı, final/const temel ayrımının üzerine kurulur)

Factory mevcut veya yeni uygun nesne döndürebilir; kendi this alıcısı yoktur, null dönemez. Generative kurucu alanları kurar. Aynı sınıfa generative yönlendirme : this(...), factory yönlendirmesi = Hedef.kurucu biçimindedir; ayrı gövde eklenmez.

Const kurucu bildirmek her çağrıyı const yapmaz. Const bağlam sabit argüman ister ve eşdeğer sabit nesneleri kanonik kimlikte birleştirir. final yerel bağ tek başına sabit ifade değildir. Cache kimliği ise tablonun içeriği ve yaşam süresine bağlıdır; temizlenince yeni normal nesne kurulabilir.

Ham kurucunun izin verdiği durum ile fromText gibi giriş yolunun doğrulama sözleşmesini ayır. Dışarıdan yazılabilen cache, anahtar ile nesne alanlarının uyumunu garanti etmez.

[[MOC_Dart]]
