# F19_M05 — Yazılı çözüm

Microsoft Store üzerinden MSIX dağıtımında Store paketi imzalar ve güncellemeyi teslim eder. Doğrudan MSIX dağıtımında yayıncı hedef cihazın güveneceği imzadan sorumludur ve App Installer tanımıyla güncelleme denetimi yapılandırabilir. Bu örnekte herkese açık dağıtım ve hazır güncelleme kanalı için Store yolunu seçiyorum. Kuruluşun kendi dağıtım politikasını kullanması gerekiyorsa doğrudan MSIX de gerekçeli bir seçim olabilir.

Release çıktısındaki EXE, Flutter motoru ve varsa eklenti DLL'leri, `data` dizini ve gerekli çalışma zamanı bağımlılıkları teslim planına girer. Sürüm artar ve paket ailesi korunur.

| Senaryo | Başlangıç | Kabul ölçütü ve kanıt |
|---|---|---|
| Temiz kurulum | Uyumlu x64 Windows, kurulu sürüm yok | Paket kurulur, uygulama açılır. Kurulu sürüm ve açılış gözlemi kaydedilir. |
| Yükseltme | `1.0.0.0` kurulu, örnek not kaydedilmiş | `1.1.0.0` kurulur ve not okunur. Önceki ve sonraki sürüm ile veri gözlemi kaydedilir. |
| Güvenilmeyen imza | Hedef cihaz ilgili imzaya güvenmiyor | Doğrudan paket kurulumunun reddedildiği gözlenir. Windows tanısı kaydedilir. |

İmzadan sonra paket içeriği değiştirilirse bütünlük doğrulaması bozulur. Değişiklik gereken durumda yeni paket hazırlanır, imzalanır ve dağıtım öncesi doğrulanır.
