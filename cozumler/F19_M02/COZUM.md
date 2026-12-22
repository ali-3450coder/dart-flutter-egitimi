# F19_M02 örnek çözümü

Visual Studio kurulu olmayan bir makinede `vswhere` standart konumda bulunmaz, üç Visual Studio alanı bu yüzden `null` kalır. Kayıtlı veya standart SDK kökü bulunmadığında x64 aday listesi boştur. Bu sonuçtan yalnız sorgu aracının konumu ile taranan SDK kökü hakkında sonuç çıkar.

Visual Studio Installer’da mevcut örnek varsa **Modify** üzerinden masaüstü C++ iş yükünü ve bağlı MSVC, CMake ve SDK seçimlerini incele. Örnek yoksa resmî Flutter Windows kılavuzundan Visual Studio edinme adımını izle; yeni örnekte aynı bileşenleri seç. Kurulum kararı verildiğinde önce lisans koşullarını, Installer’ın disk alanını ve varsa yönetici gereksinimini incele. Ardından envanteri tekrar al, `flutter doctor -v` ile Flutter’ın seçtiği örneği kontrol et ve uygun bir Flutter projesinde gerçek Windows derlemesini doğrula.
