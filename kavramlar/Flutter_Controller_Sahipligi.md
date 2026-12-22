# Flutter controller sahipliği

İlk öğretim: [[F11_M02]]. · İlgili: [[Flutter_Form_Dogrulama]] (controller'ın form alanı doğrulamasında kullanıldığı sonraki modül)

TextEditingController editing value tutar: text, selection, composing.
onChanged kullanıcı metin değişimidir; controller listener programatik/selection değişimini de alır.
Listener içinde körlemesine metin yazma; tekrar bildirim ve IME composing çekişmesi doğabilir.
Metin ve seçimi birlikte değiştirmek için tek value ataması kullan. Offset UTF-16'dır; görünür harf sayısı değildir.
Yaratan State owned controller'ı dispose eder. Parametreyle alan child borrowed kaynağı dispose etmez;
yalnız kendi listener kaydını kaldırır. initState ilk kayıt, didUpdateWidget değişen kaynaktan eski
kaydı kaldırıp yeniye bağlama, dispose son kaydı bırakma yeridir. Aynı callback referansını kaldır.
Kaynak ile widget yaşam ömrünü ayrı test et. Gerçek IME/cihaz davranışı tester fixture'ından çıkarılamaz.
