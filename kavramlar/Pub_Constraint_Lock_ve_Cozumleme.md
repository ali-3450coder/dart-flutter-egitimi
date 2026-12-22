# Pub constraint, lock ve çözümleme

İlk öğretim: [[F05_M08]]. · İlgili: [[Paket_ve_Pubspec]] (pubspec'in bildirdiği bağımlılık aralığı, burada lock dosyasıyla çözümlenir)

Pubspec istenen kaynak/aralık, lock çözülen kayıt, package_config URI-konum eşlemesidir. SDK constraint ile dependency constraint ayrı taleplerdir. get uygun lock'u korur; upgrade yeniden aday seçer; outdated raporlar. Direct/dev/transitive sınıfları köke göre belirlenir; bağımlılığın dev'i tüketiciye yayılmaz. Path kaynağı lock ile içerik olarak donmaz. Dart ^0.0.3 aralığı <0.1.0'a kadar gider; başka ekosistem kuralı varsayma. Application lock'u commit eder; yeniden kullanılabilir library için resmi varsayılan commit etmemektir. Eğitim fixture'ı ürün politikası değildir.
