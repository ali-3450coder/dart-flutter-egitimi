# F06_M04 çözüm gerekçesi

main.dart tam çözümdür. Future.wait iki çağrıyı toplar; await tek List<String> sonucunu verir. limitedLabel yalın Future iletimidir; yerel catch/finally gerekmeyen yerde async zorunlu değildir. onTimeout String yedek sağlar. Kaynak ancak limitedLabel sonucu alındıktan sonra tamamlandığından zaman yarışı yoktur. Yedek asıl Future'ı değiştirmez.

Gerçek exit 0:

```text
[A, B]
yedek
geç sonuç
Sayı: 7; çağrı: 3; aralar: [10, 20]
```

Alternatif: limitedLabel async gövdesinde return await kullanılabilir; burada ek yerel hata sınırı oluşturulmadığı için doğrudan return daha az kodla aynı sözleşmeyi sunar. E03'te maxAttempts=1 toplam bir girişim, sıfır backoff demektir; kayıp yanıt geçici hatası dışarı taşınır, yan etkinin uygulanmış olması yine mümkündür.

Retry iki geçici hatadan sonra üçüncüde başarı verir. Pause callback'i süreyi listeye kaydeder; bu duvar saati ölçümü değildir. 10 ve 20 isteği görülür, başarılı turdan sonra bekleme yoktur.
