# F14_M02 çalışma dosyaları

`model.dart`: doğrulama ve DTO→domain. `run.dart`: ağsız deterministik davranış denetimleri. `dart_local.py`: mevcut Dart SDK runner'ı; yalnız çocuk süreçte yerel cache/analytics ortamı, global değişiklik yok.

[[CALISMA_DUZENI]] uyarınca `exercises/F14_M02` klasörünün tamamını dosya gezgininde `ogrenci/calisma/F14_M02` konumuna kopyala; mevcut çalışmanın üzerine yazma. `exercises/` sabit kaynaktır. Kopyada `python -X utf8 -B dart_local.py run run.dart` RED: `Bad state: mapping trim`. `model.dart` içindeki `mapDomain` başlık argümanını `trim()` ile normalize et; diğer sınırları değiştirme. GREEN: üç PASS ve exit0. Ayrı çözüm cozumler altında; bağımsız ödevin çözümü verilmez.

Tam sözleşme, yeni API açıklamaları ve bağımsız ödev `modules/F14_M02.md` dosyasındadır. Bu kod HTTP, UTF8 byte veya gerçek cihaz kanıtı üretmez; gelen String'in sözleşmesini sınar.
