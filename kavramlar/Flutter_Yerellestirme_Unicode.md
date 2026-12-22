# Flutter yerelleştirme ve Unicode

İlk öğretim: [[F11_M08]]. · İlgili: [[String_ve_Unicode]] (UTF-16/rune/grapheme ayrımı genel ilkesinin l10n modülünde somutlaşması)

ARB metin sözleşmesidir; gen-l10n bunu lib/generated altında tipli kaynağa çevirir. MaterialApp locale + supportedLocales + delegates yapılandırır; of(context) alt context ister. Tarih locale'i saat dilimi değildir. String.length UTF-16 birimi, runes code point, characters grapheme sayar. Locale seçimi toUpperCase'i Türkçe yapmaz. Öğrenci uygulaması [[CALISMA_DUZENI]] ile ayrı kopyadadır.
