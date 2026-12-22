# Yönlendirmeli uygulama çözümü

Öğrenci kopyasında ilk commit sonrasında main.dart mesajını `Kaynak geçmişte.` yap. `git diff -- main.dart` ile değişikliği gör; `git add -- main.dart`, ardından `git diff --staged -- main.dart` ve `git commit -m 'Mesaji guncelle'` çalıştır. `git status --short` boş, `git log --oneline` iki kayıt olmalı. Dart koşumunda yeni mesaj görünür.

Neden: add yalnız o andaki içeriği hazırlama alanına alır; commit hazırlanan içeriği kaydeder. Bütün klasörü eklemek yerine adı belli dosyayı seçmek kapsamı görünür tutar. Alternatif: henüz commit edilmemiş hazırlığı `git restore --staged -- main.dart` ile kaldırabilirsin; dosyadaki düzenleme kalır. Bu alternatif ikinci commit'i tamamlamaz.

Bu dosya küçük uygulamanın çözümüdür; faz kabulünün veya bağımsız ödevin hazır cevabı değildir. Çözümü `python -X utf8 -B code/F00_M07/verify.py solution` ile doğrula.
