# F19_M01 örnek çözümü

Örnek bir envanterde Flutter, Dart ve VS Code komut yolları çözümlenir; `cl`, `cmake` ve `ninja` ise sıradan bir terminalin PATH aramasında bulunmayabilir. Standart `vswhere.exe` ve taranan SDK başlıkları da yoksa bu veriler masaüstü derleme araç zincirinin hazır olduğunu doğrulamaya yetmez. Özel yükleme dizini veya geliştirici terminali sonucu değiştirebilir.

Flutter ve Dart kurulumlarını koru. Önce mevcut Visual Studio Installer durumunu ve olası özel kurulum dizinini doğrula. Visual Studio kuruluysa gerekli C++ iş yükünü mevcut örneğe ekleme yolunu değerlendir. Kurulum bulunmuyorsa resmî Flutter sayfasından Visual Studio için `Desktop development with C++` iş yükünü ve bağlı bileşenleri doğrula. Kurulumu ayrı uygulama adımı olarak planla. Sonrasında envanteri tekrar al, Windows ve Visual Studio satırlarını `flutter doctor -v` ile kontrol et ve sonraki modüllerde gerçek derleme ile sınamayı kaydet.
