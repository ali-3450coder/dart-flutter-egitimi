# F07_M07 — Sabit başlangıç

[[F07_M07]] bölüm7–8. [[CALISMA_DUZENI]] uyarınca `exercises/F07_M07` klasörünün tamamını dosya gezgininde `ogrenci/calisma/F07_M07` konumuna kopyala; mevcut çalışmanın üzerine yazma.

Ana bağımsız görev homework.dart içindeki readReversed fonksiyonudur: aynı güvenilen DLL ile1..16 byte al, ters sırada Dart'a ait bağımsız liste döndür. Native/Dart ABI eşleşmesi, dönüşümden önce guard, native NULL kontrolü, eşleşen destroy, finally ile başarı/hata temizliği ve borrowed view kaçmaması zorunludur. failAfterAllocation:true başarılı tahsisten sonra StateError('işleme hatası') vermeli; her iki yolda native canlı0 olmalı. Ayrıntılı hata/kabul sözleşmesi ders bölüm8'de. Başlangıç çözüm içermez; UnimplementedError kasıtlıdır.

Öğrenci dizininde `python -X utf8 run_native.py homework` örneği; `python -X utf8 run_native.py test` kabul kontrolleri. Önce Windows x64 mevcut Dart/GCC yollarının varlığını doğrula; sürücü kurulum yapmaz. homework_contract.dart testidir, çözüm değildir. Geçici DLL kendi .dart_tool alanında silinir; ana C kaynağı değiştirilmez.

Küçük yönlendirilmiş uygulama: code/F07_M07/buffer.dart ve main.dart dosyalarını öğrenci kopyasında native_demo/ altına al, read(4)'ü read(6) yap; `python -X utf8 run_native.py practice` byte[1,2,3,4,5,6],canlı0 hedefler.

main.dart sumBytes ek görevidir:1..16 eleman, her byte0..255; toplam; girdiye dokunma; ihlalde RangeError. Bu yardımcı görev ana FFI kabulünün yerine geçmez.
