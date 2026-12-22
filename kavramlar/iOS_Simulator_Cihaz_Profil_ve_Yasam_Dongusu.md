# iOS Simulator, cihaz, profil ve yaşam döngüsü

[[F20_M04]] · [[MOC_Platformlar]] · İlgili: [[Android_Yasam_Dongusu_ve_Durum_Geri_Yukleme]] (yaşam döngüsü/kalıcı veri geri yükleme ilkesinin iOS tarafındaki karşılığı)

Simulator, sanal iOS hedefinde debug işlev akışını sınar. Fiziksel cihaz koşumu geliştirme imzası ve cihaz önkoşullarına bağlıdır. Provisioning profili imzayı, uygulama kimliğini, süreyi, izin verilen yetkileri ve profil türüne göre cihaz kapsamını bağlar. Yaşam döngüsü sinyalleri geçici işleri yönetir. Kalıcı veri kaydı, kritik işlem tamamlandığında doğrulanır ve sonraki açılışta okunur.
