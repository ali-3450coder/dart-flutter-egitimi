# Import, export ve paket sınırı

İlk öğretim: [[F05_M07]]. · İlgili: [[Paket_ve_Pubspec]] (pubspec'in tanımladığı paket kimliği, import/export sınırının temelini oluşturur)

import bir library'nin seçili açık adlarını yerel kullanıma alır; export onları tüketicilere sunar. as prefix çakışmayı çözer; show izin, hide dışlama listesidir. Import geçişli ad görünürlüğü sağlamaz. package URI lib köküne eşlenir; bin komut girişidir. lib/src dış tüketiciye kapalı sayılan tasarım geleneğidir, mekanik gizlilik değildir. _ adlar library-private kalır; part aynı library'nin parçasıdır. Cepheyi küçük tut, public iç kaynak adını private ile karıştırma.
