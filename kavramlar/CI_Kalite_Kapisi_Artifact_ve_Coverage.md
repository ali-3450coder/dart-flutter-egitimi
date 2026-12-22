# CI kalite kapısı, artifact ve coverage

İlk öğretim [[F15_M08]]. · İlgili: [[Android_Release_Kabul_ve_Magaza_Teslimi]] (CI kalite kapısı artifact disiplininin mağaza teslim kabul kanıtında somutlaşması)

Pipeline format, analiz ve davranış kapılarını sırayla çalıştırır. İlk başarısız adımda ilerleme durur. Regresyon, daha önce kabul edilen davranışın bozulmasıdır. Bir regresyon testi bilinen bozuk kaynakta RED, düzeltilmiş kaynakta GREEN vermelidir.

Artifact koşumun saklanabilir çıktısıdır. Cache yeniden kullanılabilir girdileri tutar. Coverage yürütülen kodu ölçer. Sınır durumunun sonucu denetlenmediyse yüksek coverage o davranışı kanıtlamaz. Kaynak sürümü, SDK, hedef, komut ve çıkış kodunu ilgili artifact ile bağla.
