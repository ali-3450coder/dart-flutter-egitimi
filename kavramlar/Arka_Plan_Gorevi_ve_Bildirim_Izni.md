# Arka plan görevi ve bildirim izni

İlk uygulama [[F16_M08]]. · İlgili: [[Android_ADB_ve_Calisma_Zamani_Izinleri]] (bildirim izninin Android çalışma zamanı izin modeliyle aynı kökten gelmesi)

Android `JobScheduler` bir görevi kabul edebilir ve uygun zamanda `JobService` çalıştırabilir. Kabul, tamamlanma ve bildirim görünürlüğü farklı durumlardır. Dart zamanlayıcısı sistemde iş kaydı oluşturmaz.

Android 13 ve sonrasında bu örnekteki bildirim türü kullanıcı iznine tabidir. Uygulama ve kanal ayarları da görünürlüğü etkiler. İzin reddedilirse iş sonucu uygulama içinde okunabilir. Zamanlayıcı çalışması kesin saat, force-stop veya yeniden başlatma garantisi vermez.
