# F16_M08 yönlendirmeli uygulama çözümü

`JobApi.schedule` bildirim ayarını okumadan Android'e iş numarasını gönderir. Kullanıcı izin vermediğinde de Kotlin zamanlayıcı çağrısı yapılır. Bildirim kapısı yalnız `SummaryJob.postSummary` içinde uygulanır.

Bu dizinde `flutter pub get --offline` ve `flutter test --no-pub --reporter=expanded` çalıştır. Sahte messenger testleri izin cevabını, iş planlamasını ve tamamlanma özeti alanlarını ayırır. Android işletim sistemi deneyi ve faz kabul görevi kendi [[CALISMA_DUZENI|çalışma kopyanda]] yapılır.
