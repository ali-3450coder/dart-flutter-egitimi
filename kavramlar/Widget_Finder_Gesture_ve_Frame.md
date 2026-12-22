# Widget finder, gesture ve frame

İlk öğretim [[F15_M03]]. · İlgili: [[Golden_Baseline_Font_ve_Platform]] (frame/pump sonrası görsel durumun golden karşılaştırmasıyla doğrulanması)

Finder mevcut element ağacını sorgular; tek eşleşme/tıklanabilirlik garanti etmez. Key kararlı kimlik, descendant ilgili alt ağaç sınırıdır. Metin giriş alanında da aynı metin bulunabilir. Lazy listede henüz oluşturulmamış satırı skipOffstage=false yaratmaz; önce doğru scrollable'ı hareket ettir.

Tap/drag test pointer olayı, enterText test metin girdisidir. State değişimi ile frame gözlemi ayrıdır. pump frame'i, pump(duration) testte sanal zaman+frame'i, pumpAndSettle planlanan frame'ler bitene kadar pump döngüsünü sağlar. Sonuncusu tüm dış işler tamamlandı garantisi değildir; sürekli animasyonda timeout verir. Gerçek cihaz/IME/ekran okuyucu veya piksel karşılaştırması kanıtı üretmez.

Bağlantılar [[F15_M02]] kontrollü zaman; [[F15_M01]] test kapsamı; [[F09_M08]] widget test temeli.
