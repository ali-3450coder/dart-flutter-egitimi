# Çözüm gerekçesi

Dialog yalnız `answer == true` olduğunda onaydır; false ve null iptaldir. Sheet null dönüşünü `Seçim iptal` olarak gösterir. Liste seçeneği aynı String dönüş sözleşmesini kullanır. Alternatif: String yerine enum ile yazım hatalarını tip sistemiyle sınırla; enum bu görevin zorunluluğu değildir. mounted kontrollerini ve busy kilidini koru; bunları kaldırmak null hatasını çözmez.
