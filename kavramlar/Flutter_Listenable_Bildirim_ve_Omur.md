# Flutter Listenable bildirim ve ömür

İlk öğretim: [[F12_M02]]. · İlgili: [[Flutter_InheritedWidget_Kapsam_ve_Bagimlilik]] (bildirim ve bağımlılık aktarımının birlikte çalıştığı sonraki modül)

Önceki: [[Flutter_State_Turleri_ve_Tek_Kaynak]].

Listenable veri taşımayan değişiklik sinyali için addListener/removeListener sözleşmesidir. ChangeNotifier kontrollü model metotlarından notifyListeners çağırır. ValueNotifier tek value için == eşitliğine göre otomatik bildirir; mevcut mutable listenin içini değiştirmek value ataması değildir.

Manuel aboneliği açan tüketici aynı callback ile kapatır. Kaynağı oluşturan sahip dispose eder. Builder aboneliği yönetir, ödünç aldığı kaynağın sahibi olmaz. ListenableBuilder güncel veriyi modelden okur; ValueListenableBuilder değeri callback'e verir. child veriye bağlı olmayan alt ağacı builder dışında tutar; tüm uygulamanın asla rebuild olmayacağını garanti etmez.
