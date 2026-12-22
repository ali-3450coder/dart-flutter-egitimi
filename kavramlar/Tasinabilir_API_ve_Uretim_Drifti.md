# Taşınabilir API ve üretim drifti

İlk öğretim [[F07_M06]] · [[MOC_Dart]]. · İlgili: [[Platform_Yetenegi_ve_Kosullu_Import]] (koşullu import/export mekanizması ilerleyen fazda platform yeteneği seçimi olarak yeniden kullanılır)

Public API ad/tür kadar girdi, sonuç ve hata davranışı sözüdür. Kaynak uyumu eski çağrının yeniden derlenmesi; davranış uyumu eski sözün korunmasıdır. Pub SemVer native binary/ABI uyumu garantisi değildir.

Conditional import/export dart.library.io veya dart.library.js_interop kullanılabilirliğine göre aynı API'nin hedef uygulamasını seçer. Çalışma zamanı if'i kullanılamayan import'u gizlemez. JS external/global bağlama ve toJS/toDartInt dönüşümü desteklenen değer aralığıyla belgelenir. Node JS kanıtı browser DOM kanıtı değildir.

Code generation girdiden Dart kaynağı üretir; compiler kaynağı hedefe çevirir. Drift denetimi generated dosyanın deterministik üreticiyle aynı olduğunu kontrol eder; derleme tek başına üreticiyi koşturmaz. Yerel README/CHANGELOG/LICENSE/pubspec kontrolleri pub.dev kabulü veya gerçek yayın değildir. publish_to:none bu eğitimde korunur.
