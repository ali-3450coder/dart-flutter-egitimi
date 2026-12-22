# F06_M05 çözüm gerekçesi

main.dart tam çözümdür. Her summarize çağrısı yeni tek-abonelikli controller açar; aynı akışa ikinci listen kurulmaz. Hata bir veri değildir, toplamı değiştirmez. cancelOnError false'ta 3 sonradan gelir ve done true olur; true'ta abonelik hatada iptal edildiğinden toplam2 kalır, onDone çağrılmaz. onCancel her iki yaşam döngüsünde kaynağın bırakılmasını bildirir. close ve subscription.cancel beklenir. Sayaçlar kapanıştan sonra okunur; listen sonrası hemen toplam yazmak erken olurdu.

Gerçek exit 0:

```text
kaynak bırakıldı
iptal: false; toplam: 5; hata: 1; done: true
kaynak bırakıldı
iptal: true; toplam: 2; hata: 1; done: false
```

Alternatif await for, ilk hatada iptal eder ve 3'ü toplamaz; bu yüzden false yolunun devam sözleşmesi için doğrudan uygun değildir. Broadcast seçmek de hata kurtarma politikası değildir, yalnız abonelik modelini değiştirir.
