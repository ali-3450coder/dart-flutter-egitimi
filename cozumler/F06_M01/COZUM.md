# F06_M01 — Çözüm gerekçesi

main.dart, [[F06_M01]] bağımsız ödevinin ayrı çözümüdür. Ana gövde önce başla ve bitir yazar; öncelikli microtask main sonunda boşaltılır. İlk Timer gövdesi kendi microtask'ini kaydeder; event loop ikinci Timer'a geçmeden bunu çalıştırır. Bu nedenle altı etiket istenen sıradadır. Alternatif olarak adlandırılmış parametresiz fonksiyonlar callback verilebilir; hemen çağrılmamalıdır. Gecikme süreleriyle sırayı zorlamak mekanizmayı gizler ve yük altında kırılabilir.

Bu dizinde `dart main.dart` çalıştır. Kaynak örneği stdout'u davranış kapısında 10 kez karşılaştırılır. Öğrenci bu çözümü exercises başlangıcına taşımamalı; kendi ogrenci/calisma/F06_M01 kopyasında çalışmalıdır.
