# Provider seçimi ve scope sahipliği
İlk öğretim: [[F12_M06]]. · İlgili: [[Flutter_Async_Durum_ve_Istek_Nesli]] (bu modülün kendi "Bağlantı" alanında doğrudan referans verdiği sonraki modül)
Paket seçimi gereksinim, mevcut bilgi, ömür/test sınırı ve bakım maliyetiyle gerekçelendirilir. Örneğin karar kaydı code/F12_M06/ADR.md içindedir. Ana seçim Provider + ChangeNotifier; DI constructor ilişkileri korunur.
ChangeNotifierProvider create yeni nesnenin sahibi olur ve scope sonunda dispose eder. .value mevcut nesneyi aktarır; dış sahip temizler. Consumer/watch abone olur; read olayda dinlemeden erişir. Çizilen değişken değeri read ile almak otomatik güncelleme sağlamaz.
Bağlantı: [[Dart_Constructor_DI_ve_Test_Doubles]] · [[Flutter_Listenable_Bildirim_ve_Omur]].
