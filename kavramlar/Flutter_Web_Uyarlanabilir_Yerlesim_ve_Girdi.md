---
tip: kavram
---

# Flutter web uyarlanabilir yerleşim ve girdi

İlk uygulama [[F18_M04]]. · İlgili: [[Flutter_Web_Yerel_Depolama_ve_Cevrimdisi]] (uyarlanabilir girdi katmanının yerel depolama/çevrimdışı durumuyla devamı)

- `LayoutBuilder` yerleşim kararını yerel ebeveyn kısıtlarına bağlar. Breakpoint, düzenin değiştiği sınır genişliğidir.
- `Wrap.direction` kontrollerin dizilme eksenini değiştirir. Aynı durum ve işlemler iki görünümde paylaşılabilir.
- Odak sırası Tab ile dolaşılan sıradır. `OrderedTraversalPolicy` ve `NumericFocusOrder` bu sırayı açıkça belirler.
- Standart düğme görünür ad, erişilebilir rol, klavye ve fare etkinleştirmesi sağlar. Ekran okuyucunun konuşması ayrı cihaz kanıtı gerektirir.
