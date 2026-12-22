# Flutter Router, URI ve pages

İlk öğretim [[F11_M06]]. · İlgili: [[Flutter_Navigation_Restoration]] (currentConfiguration/parser akışının restoration'da yeniden kullanımı)

Dış URI → RouteInformationParser<T> → doğrulanmış route verisi →
RouterDelegate<T> → Navigator.pages. Ters yönde currentConfiguration →
restoreRouteInformation → provider/URL. URL ve ekran için ayrı mutable gerçeklik tutulmaz.
Page konfigürasyon; Route çalışma zamanındaki yığın öğesidir. Sabit Page key kimliği, güncel
yol key'i leaf eşleşmesini belirler. onDidRemovePage state'ten kaldırmayı da yapmalıdır;
geç gelen eski page callback'i yeni route'u silememelidir.
Browser geçmişi URI durumlarını; Navigator.pages sayfa yığınını temsil eder. AppBar Back ile
browser Back aynı işlem değildir. Hash URL reload ile route'u yeniden kurar; framework restoration değildir.
Query duplicate değerlerini queryParametersAll ile denetle; normalize edilmiş URI için açık gramer kur.
