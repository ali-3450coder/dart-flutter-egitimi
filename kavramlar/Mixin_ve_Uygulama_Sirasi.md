# Mixin ve uygulama sırası

İlk öğretim: [[F04_M08]]. Önkoşul: [[Kalitim_ve_Composition]]. · İlgili: [[Sinif_Degistiricileri_ve_Library]] (with zincirinin uygulama sırası, base/final/sealed değiştiricilerin library sınırıyla etkileşime girdiği yerdir)

mixin tekrar kullanılabilir üye uygulamaları sunar; with bunları soldan sağa sınıf zincirine uygular. Son mixin'in uyumlu üyesi önceki üyeyi gölgeler; sınıfın kendi override'ı en dıştadır. Önceki gövdeyi çalıştırmak için açık super çağrısı gerekir.

on T önceki zincirin T alt türü olmasını ister ve mixin içindeki super sözleşmesini tanımlar. T kurmaz; somut üst gövdenin yerini tutmaz. Yalnız veri gereksiniminde soyut getter daha gevşek bağlılık sağlar.

mixin doğrudan kurulmaz. mixin class hem sınıf hem mixin rolündedir; on kullanamaz. Yerel Dart 3.13.4 trivial parametresiz/gövdesiz/initializersız generative kurucuyu kabul eder, parametreli olanı reddeder. Ayrıntılı resmî diagnostic ve gerçek kabul/ret kanıtı derstedir.
