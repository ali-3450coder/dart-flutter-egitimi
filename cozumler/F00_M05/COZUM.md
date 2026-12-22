# F00_M05 — Küçük uygulama çözümü

Kaynak main.dart; [[F00_M05]] içindeki E01 yapılarının tekrarıdır.

<!-- ornek:C01 -->
```dart
import 'dart:convert';
import 'dart:io';

void main() {
  stdout.encoding = utf8;
  stdout.write('Şehir: ');
  print(stdin.readLineSync(encoding: utf8));
  stdout.write('İlçe: ');
  print(stdin.readLineSync(encoding: utf8));
}
```

### C01 — Satır çözümü

İki import ile giriş/çıkış ve utf8 adları açılır. main giriş noktasıdır. stdout.encoding bu süreçte UTF-8 çıktıyı seçer. Her write isteminden sonra içteki readLineSync bir satır bekler; dıştaki print o değeri yazıp satırı bitirir. encoding adlı parametreye utf8 verilir; retainNewlines varsayılan false kalır. İkinci çift ilk satırdan sonra yürür. Yeni Dart yapısı yoktur.

### C01 — Gözlem

Gerçek UTF-8 girdisi İzmir ve Çeşme satırlarıdır. Gerçek standart çıktı:

```text
Şehir: İzmir
İlçe: Çeşme
```

Çıkış 0; baytlar behavior denetiminde birebir karşılaştırılmıştır. İki değeri saklamak henüz gerekli olmadığından iç içe çağrılar seçildi. Bağımsız rapor.dart ödevinin çözümü verilmez.
