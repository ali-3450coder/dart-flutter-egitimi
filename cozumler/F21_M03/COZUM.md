# F21_M03 — Yönlendirilmiş çözüm

İlk sürüm sunucuda A kullanırken istemci A ve kontrollü yedek B'yi kabul edecek şekilde hazırlanır. Sunucuyu B'ye geçirmeden önce desteklenen istemci sürümlerinin B'yi içerdiğini doğrula. Geçişte sunucu B kullanır, henüz istemciler A ve B'yi kabul eder. Eski A kaldırılırken B güncel, C yeni kontrollü yedek olur. A artık izin kümesine girmez. Her aşamada standart sertifika doğrulaması yapılır. Uyuşmazlıkta bağlantı kesilir.

Pinning için işletim yükü sürdürülemiyorsa varsayılan güven zinciri ve standart doğrulama ile tasarlanan seçenek değerlendirilebilir. Bağımsız ödevin çözümü bu dosyada bulunmaz.
