# Sınıf değiştiricileri ve library

İlk öğretim: [[F04_M09]]. Önkoşul: [[Mixin_ve_Uygulama_Sirasi]]. · İlgili: [[Kapsulleme_ve_Library]] (library sınırı/part kavramı, değiştiricilerin kapsama kuralını genişlettiği yerdir)

import başka library'yi görünür yapar; part ve part of dosyaları aynı library'de toplar. Aynı klasör izin sınırı değildir.

Dış library'de base implements yolunu; interface extends yolunu; final her iki doğrudan alt tür yolunu kapatır. Sealed ayrıca örtük abstract ve doğrudan seçenek kümesi kontrollüdür; switch kapsam denetimine temel olur. Abstract kurulmayı kapatır, tek başına dış alt türü kapatmaz.

Base/final alt türler base/final/sealed işaretli olmalıdır; aynı library bu gereği kaldırmaz. Sealed'ın açık bir doğrudan alt sınıfı dışarıdan genişletilebilir; onun tür kalıbı dolaylı çocuklarını kapsar. Final class değişmez nesne anlamına gelmez.

Olumlu part/import deneyleri, modifier birleşimleri ve 16 gerçek ret: code/F04_M09/verify.py; özgün tanıları `python -X utf8 -B code/F04_M09/verify.py risk` ile kendin üret.
