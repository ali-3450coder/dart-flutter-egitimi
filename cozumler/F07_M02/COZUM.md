# F07_M02 küçük uygulama

finally hem normal dönüşte hem hata yolunda çalışır. await release() temizlik Future'ını sahiplenir; sayaç başarılı tamamlanan test callback'inin bir kez çağrıldığını gösterir. Bu model gerçek dosya tanıtıcısı değildir; gerçek dosya kanıtı dersin resources.dart dosyasındadır. Alternatif olarak her catch/dönüş noktasında release yazmak mümkündür, fakat yeni çıkış yolu eklenince unutulabilir. finally bu tekrarı azaltır. Temizlik de hata verebilir; bu küçük alıştırmada callback hatasızdır, genel çift hata politikası bağımsız ödevde açıkça istenir.
