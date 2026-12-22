# F00_M03 — Yönlendirilmiş uygulama çözümü

[[F00_M03]] küçük uygulamasının tam çözümü aynı dizindeki main.dart dosyasıdır.

<!-- ornek:C01 -->
```dart
void main() {
  print('Dart hazır.');
  print('İlk değişiklik tamam.');
}
```

### C01 — Satır çözümü

main giriş noktasıdır; iki print çağrısı sırayla çalışır ve ayrı satırlar yazar. Tırnaklar metni sınırlar; noktalı virgüller çağrı ifadelerini bitirir. Burada yeni API veya operatör yoktur; satır çözümü F00_M03 E01 ile aynıdır. 

### C01 — Gözlem

Gerçek koşum çıktısı:

```text
Dart hazır.
İlk değişiklik tamam.
```

Davranış denetimi iki Türkçe çıktı satırını UTF-8 ile birebir karşılaştırır; süreç sonucu 0’dır.

Tek print içinde satır sonu kaçışı henüz öğretilmediğinden iki çağrı seçildi. Bağımsız kart.dart ödevinin çözümü verilmez.
