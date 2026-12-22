# F12_M07 çözüm gerekçesi
Her tamamlanma, hem model ömrünü hem güncel istek kimliğini kontrol eder. Sadece hata kolunu korumak eski başarıyı engellemez. Kimliği başlatmada artır; başarı ve hata dönüşünde karşılaştır.
Bağımsız reset ödevi önce kimliği artırarak bekleyen ekran sonucunu geçersiz kılar, sonra alanları initial sözleşmesine getirir ve bildirir. Kaynak Future'ı hâlâ tamamlanır; bu gerçek ağ iptali değildir. Alternatif: durum nesnesini tek immutable yapı yapmak ileride düşünülebilir; bu modülde yeni mimari katmanı gerekmez.
