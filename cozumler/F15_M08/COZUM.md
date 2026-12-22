# F15_M08 küçük uygulama çözümü

lib/reservation.dart son karşılaştırmasında reserved < capacity kullanılır. Eşitlikte slot kalmadığı için false gerekir. Geçersiz kapasite ve negatif mevcut sayı kontrolleri korunur.

Başlangıçta full_capacity_rejected başarısız olur. Düzeltmeyle aynı pipeline'ı yeni artifact dizininde çalıştır. Format, analiz ve test sıfır koduyla bitmeli. Bu dizin küçük konsol laboratuvarının çözümüdür.
