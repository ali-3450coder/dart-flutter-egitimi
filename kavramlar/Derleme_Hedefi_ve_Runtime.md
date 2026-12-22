# Derleme hedefi ve runtime

İlk öğretim: [[F07_M01]]. · İlgili: [[Tasinabilir_API_ve_Uretim_Drifti]] (hedef/runtime ayrımının platform adaptörü ve conditional import ile somutlaştığı doğrudan sonraki adım)

JIT çalışma sırasında, AOT çalıştırmadan önce makine kodu üretir. VM çalışma altyapısıdır; bu stratejilerden biriyle eşanlamlı değildir. AOT da bellek ve tür hizmetlerine ihtiyaç duyar. Dart dilinin anlamı ile platform kütüphanelerinin kullanılabilirliği farklı katmanlardır.

JS ve WebAssembly hedef biçimleridir. Derleme ürününü elde etmek gerçek ortamda çalıştırıldığını kanıtlamaz. Varsayılan Dart Wasm web çıktısının JS başlatıcısı bulunur. Yerel exe hedef işletim sistemi ve mimariye bağlıdır. F07_M01 yalnız Windows JIT/AOT koşumunu ve JS/Wasm derlemesini doğrular; Node negatif deneyi browser koşumu değildir.

Karar: önce dağıtım ortamını belirle, ardından gerekli API'leri ve aynı hedefte gerçek davranışı doğrula. Hız üstünlüğü için derleyici adı yeterli değildir; ölçüm `F07_M03` içindedir. Platform adaptörleri `F07_M06` kapsamıdır.
