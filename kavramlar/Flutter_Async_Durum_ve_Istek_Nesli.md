# Asenkron durum ve istek nesli
İlk öğretim: [[F12_M07]]. · İlgili: [[Flutter_Immutable_Snapshot_ve_Build_Deltasi]] (istek nesli kontrolünün immutable snapshot yayımına dayanması)
Initial istek yok; loading bekliyor; empty başarılı boş sonuç; error beklenen çalışma hatası; success dolu sonuçtur. Boş liste bu beş nedeni tek başına ayıramaz. Durum model tarafından geçişlerle birlikte yönetilir.
Her load yeni nesil kimliği alır. Await sonrasında kimlik güncel değilse yanıt yayımlanmaz; model kapanmışsa state/bildirim güncellenmez. Sonucu yoksaymak kaynak Future'ını iptal etmez. Guard başarı ve hata yolunda da gerekir.
Completer testte hangi isteğin ne zaman bittiğini elle seçer; gerçek ağ/süre uyutmadan ters sıra yeniden üretilebilir.
Bağlantı: [[Flutter_Provider_Secimi_ve_Scope_Sahipligi]] · [[Dart_Constructor_DI_ve_Test_Doubles]].
