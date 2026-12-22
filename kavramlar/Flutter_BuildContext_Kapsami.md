# BuildContext ve ata kapsamı
İlk öğretim [[F09_M05]]. · İlgili: [[Flutter_InheritedWidget_Kapsam_ve_Bagimlilik]] (context'in ağaç konumu aramasının InheritedWidget bağımlılık sözleşmesinde somutlaşması)

Element, BuildContext arayüzünü uygular; context bir
global uygulama adresi değil belirli ağaç konumuna erişimdir. Scaffold.of(context)
en yakın ata ScaffoldState'i arar. Aynı build'in yeni döndürdüğü Scaffold, build'in
kendi context'inin altında olduğundan bu context ile bulunmaz. Builder veya ayrı
alt widget yeni Element/context konumu sağlar. İsim değiştirmek konumu değiştirmez.
Farklı of API'lerinin yokluk davranışı aynı varsayılmaz: Scaffold.of hata,
Scaffold.maybeOf null döndürür. Context'i kalıcı saklama; async gap/mounted ve
State yaşam döngüsü F09_M06'da ele alınacaktır.
