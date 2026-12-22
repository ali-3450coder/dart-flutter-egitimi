# Test katmanları ve kanıt sınırı

İlk öğretim: [[F15_M01]]. · İlgili: [[CI_Kalite_Kapisi_Artifact_ve_Coverage]] (test katmanı ayrımının CI kapısında coverage/regresyon ölçütüne bağlanması)

Unit tek davranış birimini, widget UI bileşeninin sözleşmesini, integration birden çok uygulama parçasının birlikte çalışmasını sınar. Dosya adı ve import sayısı tek başına kategori belirlemez.

Subject, gerçek/değiştirilmiş bağımlılıklar, assertion ve runner ortamını birlikte kaydet. Hostta integration_test başarısı fiziksel cihaz başarısı değildir. Browser smoke gerçek tıklama akışı kanıtıdır; Android plugin/DB veya server eşzamanlılık kanıtı değildir. Coverage satır çalışmasını ölçer; doğru assertion veya tüm hata senaryolarını garanti etmez.

Bağlantı: [[F12_M05]] DI/test doubles; [[F09_M08]] widget temeli. Sonraki zaman determinismi F15_M02 içindedir.

