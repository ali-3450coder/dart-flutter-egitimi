# Windows C++ iş yükü ve SDK

İlk uygulama [[F19_M02]]. · İlgili: [[Flutter_Windows_Cihaz_ve_Tani]] (SDK/derleyici envanterinin flutter doctor tanısıyla doğrulanması)

- **MSVC**, Microsoft’un C ve C++ derleyici araç zinciridir. Derleyici ve bağlayıcı ayrı görevler üstlenir.
- **Windows SDK**, Windows API başlıkları, kütüphaneleri ve ilgili araçları sağlar. Hedef mimarisiyle uyumlu kütüphaneler gerekir.
- **CMake**, kaynak ve hedef tarifinden derleme sistemi yapılandırması üretir. Flutter’ın seçtiği generator’ı gerçek derleme logunda doğrula.
- **Bileşen kaydı**, Installer’ın hangi örneğe hangi bileşenin yazıldığını bildirir. Dosya ve gerçek derleme sonucunu ayrı kontrol et.
