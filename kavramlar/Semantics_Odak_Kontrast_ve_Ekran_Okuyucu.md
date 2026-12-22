# Semantics, odak, kontrast ve ekran okuyucu

İlk öğretim: [[F15_M06]]. · İlgili: [[Flutter_Web_Uyarlanabilir_Yerlesim_ve_Girdi]] (semantics/odak sırası ilkesinin web platformunda tekrarı)

Semantics anlam/rol/değer/eylem ağacıdır; görsel ağaç veya duyulan konuşma değildir. Native düğme rol ve keyboard activation altyapısını zaten sağlar. Child Semantics label/value native düğümle birleşebilir; ExcludeSemantics yalnız yerini açıklayıcı etiketin aldığı iç metne uygulanır, bütün kontrolü gizlemek için değil.

FocusTraversalOrder klavye sırasıdır; ekran okuyucu gezinmesinin yerine geçmez. Android48×48 ve iOS44×44 tap guideline'ları hostta semantic hedefi ölçer; gerçek platform testi değildir. WCAG2.2 hedef minimumu24 CSSpx/istisnalarla farklı bir ölçüttür.

Normal metin kontrast hedefi4.5:1; büyük metinde3:1. textContrastGuideline yaklaşık render renk analizi yapar, bütün metinleri ve WCAG maddelerini garanti etmez. TalkBack focus/activation ve konuşma metni overlay'i gerçek servis kanıtı olabilir; işitilen konuşma için gerçekten dinleme gerekir. Semantics assertion bunu ispatlamaz.
