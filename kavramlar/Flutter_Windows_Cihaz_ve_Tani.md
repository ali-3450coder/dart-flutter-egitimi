# Flutter Windows hedefi ve araç zinciri tanısı

İlk uygulama [[F19_M03]]. · İlgili: [[Flutter_Windows_Pencere_ve_Platform_Kanali]] (doctor/derleme kanıtının runner penceresi ve platform kanalı çalışmasına bağlanması)

- **Cihaz kimliği** Flutter’ın çalıştırma hedefini seçmesine yarar. Yerel Windows hedefinin kimliği genellikle `windows` olur.
- **Flutter doctor** SDK ve platform araçları için bulduğu durumları listeler. `-v` ayrıntılı tanı ister.
- **Windows build** yerel projenin C++ araç zinciriyle derlenip çıktı vermesidir. Cihaz görünürlüğü ve doctor sonucu, bu ayrı doğrulamanın ön koşul bilgisidir.
