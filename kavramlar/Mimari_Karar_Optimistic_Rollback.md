# Mimari karar, optimistic state ve rollback
İlk öğretim: [[F12_M09]]. · İlgili: [[Depolama_Dosya_Anahtar_Deger_Veritabani]] (bu modülün kendi metninde doğrudan referans verdiği sonraki fazın ilk modülü)

ADR bağlam, seçenek, karar, bedel, test ve yeniden değerlendirme tetikleyicisini saklar. Aşırı soyutlama gerçek değişme nedeni olmadan dolaylılık eklemektir.
Optimistic state onaydan önce yerel aday gösterir; hata eski snapshot'a dönülmesini gerektirir. Single-flight beklerken ikinci niyeti kabul etmez. Yerel geri dönüş sunucu transaction'ı veya iptal değildir.
Domain katmanı karmaşık/tekrar edilen iş kuralını ayırmak gerektiğinde; generated serialization model sayısı/tekrar üretim maliyetini haklı kıldığında değerlendirilir. [[Flutter_UI_Repository_Service_Sorumlulugu]] · [[Flutter_Immutable_Snapshot_ve_Build_Deltasi]].
