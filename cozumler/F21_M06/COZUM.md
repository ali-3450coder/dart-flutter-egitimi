# Olay alanı ve değer denetimi çözümü

`emit_events.py` olay türü izin listesine `document_edit` ekler. Sonuç izin listesi her iki eyleme uygulanır. Çıktı sözlüğü yalnız iki alan içerir. Yeni eylem dalı için ayrı bir çıktı sözlüğü kurmak yerine ortak kayıt biçimi kullanılır.

Bu dizinde `python -X utf8 -B emit_events.py` çalıştır. İki okuma ve iki düzenleme kaydı görmelisin. Düzenlemedeki serbest metin sonucu filtrelenir, düzenleme notu çıktı sözlüğünde yer almaz.
