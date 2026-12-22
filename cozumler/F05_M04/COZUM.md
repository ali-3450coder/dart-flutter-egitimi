# F05_M04 — Ayrı çözüm

practice.dart yalnız başlangıçtaki Directory(path) yanlışını File(path).createSync(exclusive: true) ile düzeltir. .txt uzantısı Directory nesnesini dosyaya dönüştürmez. Beklenen File var: true, Directory var: false.

main.dart bağımsız ödevde iki sabit adı kabul eder; genel path ayrıştırıcısına gerek yoktur. Ad kontrolü dosya oluşturmadan önce yapılır. Geçici kök script'in yanındadır; canonical parent/tür/prefix kontrolü recursive temizlemeden önce uygulanır. Ret dalındaki return da finally'den geçer. Özel alan tek süreçte kontrol edilir; bu API saldırganın eşzamanlı değiştirdiği kökte güvenli dosya açma garantisi değildir.

Alternatif: çok sayıda ad gerekiyorsa dersteki dar allowlist kullanılabilir; genel kullanıcı yolunu startsWith ile sınırlamak yeterli değildir. Gerçek ürünün dosya içeriği M05, kaynak yaşam süresi M06 konusudur. Bu örnek yalnız boş dosya yaratır, yazı/JSON/CSV işlemez.
