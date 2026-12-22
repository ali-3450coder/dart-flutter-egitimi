# Paket ve pubspec

İlk öğretim: [[F00_M06]]. · İlgili: [[Import_Export_ve_Paket_Siniri]] (pubspec'in tanımladığı paket kimliği, import/export sınırı kurallarının temelini oluşturur)

Paket kökünü pubspec.yaml tanımlar. name kimliği, environment/sdk sürüm sınırını belirtir; SDK kurulumu yapmaz. bin giriş, lib kütüphane kaynakları içindir. package: adresi paket kimliği üzerinden lib içine bağlanır. Uygulamada lockfile çözümü korur; .dart_tool makineye özgü üretilir. Lockfile SDK kurulumunun yerine geçmez.

[[MOC_Dart]].
