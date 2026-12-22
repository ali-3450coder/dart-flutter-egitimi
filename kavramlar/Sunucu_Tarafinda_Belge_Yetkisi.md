# Sunucu tarafında belge yetkisi

[[F21_M04]] · [[Kimlik_Yetki_ve_Oturum]] · [[Tehdit_Modeli_ve_Guven_Siniri]] · İlgili: [[HTTP_Kimlik_Yetki_ve_Oturum]] (yetki kararının HTTP kimlik/oturum sınırındaki genel karşılığı)

Yetki kararı, doğrulanmış hesabın seçilen belge üzerinde belirli işlemi yapmasına izin verilip verilmediğini söyler. İstekte belge kimliği seçilir. Sunucu, hesabın kimliğini doğrulanmış oturumdan, sahipliği kendi kaydından, eylemi isteği karşılayan işlevden alır.

Sunucu, korunan işlemi başlatmadan önce politikayı çağırır. İzin kuralı yoksa ret döner. Düzenleyici kümesine üyelik belge sahipliğinden ayrı bir koşuldur. Testlerde her koşulu tek tek değiştirip izin ve ret kararlarını gözle.
