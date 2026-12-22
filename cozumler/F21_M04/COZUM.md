# F21_M04 — Belge düzenleme çözümü

Okuma kuralı iki koşul ister. Eylem okuma olmalı ve hesabın kimliği belge sahibine eşit olmalı. Düzenleme kuralı ayrı bir dalda üçüncü koşulu ekler. Hesap, sunucudaki `_editors` kümesinin üyesi olmalı. Kayıt ve kimlik için erken ret her iki dalı kapsar.

Küme bu yerel örneğin sabit kaydıdır. Birden çok belge türü bulunan üründe izinler sunucu tarafında kaynak türüne göre tanımlanabilir. Üyeliği belge sahipliğinden bağımsız test etmek, iki koşuldan birinin silindiği regresyonu yakalar.

`cozumler/F21_M04` dizininde `dart main.dart`, `dart check_allowed.dart` ve `dart check_denied.dart` çalıştır. Beklenen satırlar sırasıyla `Okuma izinli.`, `OWNER_AND_EDITOR_RULES_ALLOWED` ve `UNAUTHORIZED_ACTIONS_DENIED`.
