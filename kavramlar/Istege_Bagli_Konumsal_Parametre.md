# İsteğe bağlı konumsal parametre

İlk öğretim [[F03_M04]]. Önce [[Adli_Parametre_ve_Varsayilan]] ve [[Konumsal_Parametre_ve_Ozyineleme]]. · İlgili: [[Fonksiyon_Tipi_ve_Callback]] (parametre grubu seçimi, fonksiyon tipi imzasında da korunan bir sözleşmedir)

Bildirimde [] içindeki son parametreler atlanabilir; çağrıda sıra geçerlidir. Bir sonraki değeri verirken önceki yeri boş bırakamazsın. Nullable ara girişte null gerçek bir yer tutucu olabilir; non-null girişte null varsayılanı çağırmaz, tür hatasıdır. Varsayılan yalnız argüman yokken uygulanır.

Bir fonksiyon zorunlu konumsal girişlerden sonra ya isteğe bağlı konumsal [] ya adlı {} grubu kullanır; ikisini aynı bildirimde birleştiremez. [] parametre bağlamında grup, [] liste ifadesinde koleksiyondur. Benzer yazım aynı anlam demek değildir.
