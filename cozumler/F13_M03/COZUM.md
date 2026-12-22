# Küçük uygulama çözümü
updatePages SQL'i önce yeni sayfa değerini, sonra hedef kimliği bekler. Liste [pages, id] olmalıdır. Ters sıra doğru SQL'e yanlış veri bağlar; parametreli olmak tek başına iş mantığını doğrulamaz.

Repository SQL bağımlılığını tek sınıfta tutar; bağlama SQL injection riskini sınırlar. Alternatif adlandırılmış parametreler sıra karışıklığını azaltabilir, yine doğru eşleme gerekir. Bağımsız ödev çözümü burada bulunmaz.
