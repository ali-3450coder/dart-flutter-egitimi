# FFI: sahiplik, ABI ve pointer ömrü

İlk öğretim: [[F07_M07]]. Önceki model: [[F07_M02]]. · İlgili: [[Platform_Kanali_ve_FFI]] (ABI/sahiplik ve thread sınırı, ilerleyen fazda platform kanalı ile FFI birleşiminde yeniden karşımıza çıkar)

FFI farklı dildeki native fonksiyonları çağırır. ABI; imza, tür genişliği, çağrı kuralı, sembol ve mimari sözleşmesidir. Pointer türü geçerli adres/uzunluk kanıtı değildir. Sahip bellek bırakmakla yükümlüdür; ödünç görünüm sahibi değiştirmez.

asTypedList kopya değildir. Native bellek bırakıldıktan sonra görünümü okumak yasaktır. List<int>.of görünümü ömrü içinde kopyalar; try/finally başarı ve Dart exception yollarında eşleşen destroy'u çağırır. malloc/free veya API'ye özel create/destroy eşleşmesini farklı allocator'la değiştirme. Null kontrolü double-free/yanlış ABI sorununu çözmez.

Native kod aynı process'te çalışır; crash güvenli Dart exception sözleşmesi değildir. GC native tahsisi kendiliğinden sahiplenmez. NativeFinalizer normal isolate-group kapanışında özel callback garantisi taşır; zamanında cleanup veya crash/exit garantisi sağlamaz. dart:ffi tarayıcı hedefinin DLL yükleme API'si değildir.
