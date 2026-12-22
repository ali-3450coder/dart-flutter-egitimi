# WebSocket ve geri basınç

WebSocket bağlantısı iki yöne mesaj taşır. Üretici tüketiciden hızlıysa bekleyen işler büyüyebilir. Bu örnekte dolu uygulama tamponu yeni işi reddeder ve gönderen tarafın hızını ayarlayabilmesi için bir meşgul yanıtı verir. Bu kural taşıma katmanı tamponlarını tek başına sınırlamaz. Örnek için [[F24_M06]]. · İlgili: [[F24_M05_Kuyruk_Idempotency_ve_Retry]] (geri basınç kuralının yeniden deneme sınırıyla birlikte aşırı yükü sınırlaması)
