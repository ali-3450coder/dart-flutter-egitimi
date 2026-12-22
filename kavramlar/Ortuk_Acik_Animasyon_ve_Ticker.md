# Örtük ve açık animasyon

İlk öğretim [[F16_M01]]. · İlgili: [[Kare_Butcesi_ve_Jank]] (ticker kaynaklı sürekli animasyonun kare bütçesi ölçümüyle sınanması)

Örtük animasyonda uygulama hedef değer, süre ve eğriyi verir. Widget aradaki ilerlemeyi yönetir. Açık animasyonda uygulama controller sahibi olur ve yönü kendisi belirler. State controller'ı initState içinde oluşturur ve dispose içinde kapatır.

Ticker ilerlemeyi kare sinyalleriyle günceller. Süre geçiş aralığıdır. Eğri geçen zamanın ne kadar görsel ilerlemeye dönüşeceğini belirler. Kontrollü pump başlangıç, ara ve son değerleri deterministik biçimde doğrular.
