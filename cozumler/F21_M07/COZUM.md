# Karar matrisi alıştırmasının çözümü

`decide` önce doğrulanmış kimlik ve kayıt varlığını arar. Okuma için sahiplik koşulu yeterlidir. Düzenleme için sahiplik yanında düzenleyici üyeliği aranır. Böylece yalnız üyeliğin veya yalnız sahipliğin yeterli olduğu yanlış kuralları ayrı testler yakalar. Yayımlama için açık izin eklenmediği için son ret dalına ulaşır.

Bu dizinde `python -X utf8 -B check_policy.py cases.json` komutunda on satırın tamamı beklenen kararla eşleşir. Son satır `Karar matrisi doğrulandı.` ve süreç çıkış kodu 0 olur. Faz kabul görevi öğrencinin kendi kanıtlarını gerektirir.
