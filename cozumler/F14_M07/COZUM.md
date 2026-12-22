# F14_M07 — Callback tüketimi

Başlangıç acceptCallback, yanlış redirect/state ve replay girişlerini reddeder; fakat doğru ilk dönüşü de false ile reddeder. Doğrulama if bloğunu koru. Hemen sonrasında consumed=true yapıp true dönmek doğru callback'i bir kez kabul eder. Önce true dönersen bayrak güncellenmez; ikinci dönüş de kabul edilerek replay testi bozulur. Tüm dönüşleri true yapmak state/redirect sınırını kaldırır.

Bu dizin tam referans kaynaklarını içerir. S256 lookup yalnız RFC tek vektör fixture'ıdır; gerçek uygulamada SDK/sağlayıcı doğrulaması gerekir. Alternatif pending kaydını başarılı dönüşte store'dan silmektir; burada tek nesnede tüketim bayrağı mekanizmayı görünür kılar. Bağımsız iki işlem ödevinin çözümü verilmez.
