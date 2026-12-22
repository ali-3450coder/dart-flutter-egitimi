# F19_M03 çözümü

Önce `flutter devices` içinde `windows` cihaz kimliğini ara. Bu kayıt Flutter’ın yerel hedefi tanıdığını gösterir. Sonra `flutter doctor -v` içinde **Visual Studio - develop Windows apps** bölümünü aç. Eksik iş yükü, SDK veya Visual Studio uyarısı bu bölümde gerekçesiyle izlenir. Doctor’ın genel sonucu diğer platform uyarılarını da kapsar. Windows için kararını ilgili bölümden ver.

Windows cihazı görünür ve Visual Studio tanısı başarısızsa, hedef algılanmış fakat Windows derleme önkoşulu doğrulanmamıştır. [F19_M02](../../modules/F19_M02.md) üzerindeki bileşen kontrolüne dön. İlgili tanı düzeldikten sonra Windows projesinde derleme ve açılış kanıtını ayrıca al.
