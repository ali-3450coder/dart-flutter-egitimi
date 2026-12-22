# Flutter geçici yüzeyler ve async sahiplik

İlk öğretim: [[F11_M07]]. · İlgili: [[Async_Await_ve_Hata_Sahipligi]] (mounted/await sahipliğinin genel async ilkesinin bu modülde dialog/sheet özelinde somutlaşması)

Dialog karar, modal sheet kısa seçim, SnackBar işlem geri bildirimi içindir. Dialog/sheet ayrı route üretir; `Navigator.pop(result)` Future sonucunu tamamlar. Seçmeden çıkış null olabilir; null onay değildir.

`await` sürerken widget kaldırılabilir. State alanlarını değiştirmeden önce `mounted`, başka BuildContext kullanılacaksa o context'in `mounted` bilgisi gerekir. Bu kontrol işi iptal etmez; geç UI sonucunu bırakır. busy kilidi aynı State'te paralel kayıt girişini engeller; sunucuda idempotency sağlamaz.

[[F11_M05]] · [[F11_M09]] · [[F11_M10]].
