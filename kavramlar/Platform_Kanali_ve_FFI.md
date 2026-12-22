# Platform kanalı ve FFI

İlk uygulama [[F16_M07]]. · İlgili: [[Arka_Plan_Gorevi_ve_Bildirim_Izni]] (platform sınırının arka plan görevi/bildirim izni senaryosunda somutlaşması)

Platform kanalı codec ile mesaj taşır. `MethodChannel` yöntem sonucu ve yapılandırılmış hata, `EventChannel` abonelik boyunca olay sağlar. Flutter plugin'i engine'e bağlandığında kanalları kurar ve ayrılırken yerel işi ve handler'ları temizler.

FFI doğrudan C ABI'sini kullanır. İmza, mimari ve callback thread kuralı uyuşmalıdır. Bu örnekte C callback adresini tutmaz ve çağrı aynı thread'de tamamlanır. Dart, callable'ı bu çağrı bitince kapatır.
