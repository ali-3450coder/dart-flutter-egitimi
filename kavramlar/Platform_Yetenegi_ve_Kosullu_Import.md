# Platform yeteneği ve koşullu import

[[F20_M01]] · [[MOC_Platformlar]] · İlgili: [[Flutter_Web_Derleme_Hedefi_ve_Renderer]] (koşullu import örüntüsünün web derleme hedefi seçiminde somut kullanımı)

Önce özelliği tanımla. Hedef tablosunda kullanılabilirlik koşulu, seçilen davranış ve doğrulama yöntemi bulunsun. Koşullu import hedefin SDK kütüphanesi desteğine göre derleme sırasında uyarlayıcı seçer. Tüm uyarlayıcılar ortak imzayı sağlar. Varsayılan uygulama desteklenmeyen durumda belirgin bir sonuç verir. Gerçek işletim sistemi, cihaz yetkileri ve ürün kabulü kendi çalışma zamanı gözlemlerini gerektirir.
