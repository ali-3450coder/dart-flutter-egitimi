# F04_M08 küçük uygulama çözümü

Frame.render önce super.render() ile önceki katmanın metnini alır, sonra köşeli ayraç ekler. Üst gövdeyi kopyalamak yerine zinciri korur. Boş metin [] olur; boşluklar korunur. Alternatif olarak ayrı bir sarmalayıcı nesneyle composition kullanılabilir: çalışma zamanında başka render bileşeni seçmek gerekiyorsa bu daha esnektir. Mixin listesi sınıf tanımında sabittir. Bağımsız ödevin çözümü burada verilmez.
