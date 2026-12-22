# F18_M06 çözümü

[host.cjs](host.cjs) içindeki medya türü tablosuna `.wasm` uzantısının `application/wasm` karşılığı eklenir. Uzantıyı `path.extname` belirler. Bu eşleşme CanvasKit’in Wasm yanıtını doğru türle almasını sağlar. Eksik dosya durumu varsayılan medya türüyle karışmaz. Dosya okuması başarısız olduğunda tür tablosuna ulaşmadan 404 üretilir.

Bu dizinde `node --test host.test.cjs` çalıştır. Test, geçici dizindeki bir dosyanın HTTP yanıt başlığını ve eksik dosyanın 404 durumunu ölçer. Geçici dosya geçerli bir Wasm modülü içermez. Gerçek Flutter çıktısının yüklenmesi ders örneğinin Chrome deneyinde ayrı doğrulanır.

Ürün barındırmasında medya türü tablosunu ters vekil veya statik sunucu yapılandırması da yönetebilir. Yayımdan önce dağıtılan adres üzerinde aynı başlığı doğrula.
