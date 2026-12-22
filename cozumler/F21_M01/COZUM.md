# F21_M01 — Yönlendirilmiş alıştırma çözümü

Sınır istemci ile not hizmeti arasındadır. Uygulama, hizmette doğrulanmış kullanıcı kimliği ve not sahipliği üzerinden erişim kararı verir. Sorumlu API ekibidir. Sentetik olarak notun sahibi için içerik görünür, başka hesaba içerik dönmez. Her iki beklentiyi sabit girdilerle doğrula. Modelde önlem sahibi yazmak kararın işlendiğini gösterir. Ürün kanıtı ayrıca gerekir.

Bir başka mimaride yetki kararı merkezi bir bileşene taşınabilir. Hizmet, kararın uygulanacağı nokta olarak kalır. Bu küçük örnekte tek hizmet içinde sorumluluğun belirgin olması daha az bağımlılık getirir.
