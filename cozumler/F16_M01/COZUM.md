# F16_M01 küçük uygulama çözümü

AnimationController yapıcısında duration: _duration kullan. Bu sabit 800 ms olduğu için ters yönde 400 ms sonunda doğrusal opaklık 0.5 kalır. 400 ms kullanan başlangıç o anda alt sınıra ulaşır. Test eşiğini değiştirmeden üç testin geçtiğini doğrula. Etkin animasyon sırasında kaldırma testi controller temizliğini korur.
