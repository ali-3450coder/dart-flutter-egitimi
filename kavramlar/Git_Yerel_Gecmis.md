# Git yerel geçmiş

İlk öğretim: [[F00_M07]]. Harita: [[MOC_Dart]]. · İlgili: [[Kaynak_Omru_ve_Staging]] (git'in index/staging alanı, dosya yazımındaki staging adımıyla aynı adı taşıyan farklı bir katmandır)

Git sürüm kontrol sistemidir: seçilmiş dosyaların anlık görüntülerini commit kayıtlarıyla ilişkilendirir. Çalışma ağacı diskteki dosyalar; index (hazırlama alanı) sonraki commit'in seçilmiş içeriği; HEAD bu dersteki normal dal kullanımında mevcut dalın son commit'ini gösterir.

`git diff` çalışma ağacı ile index'i, `git diff --staged` index ile HEAD'i karşılaştırır. `git restore --staged -- dosya` index'i HEAD'den geri yükler, çalışma dosyası kalır. `git restore -- dosya` çalışma dosyasını index'ten geri yükler; kaydedilmemiş düzenleme kaybolabilir. `git revert --no-edit HEAD` son commit'in tersini yeni commit olarak kaydeder; önceki kayıt silinmez. Temiz çalışma ağacıyla, bu dersteki doğrusal geçmişte uygulanır.

`.gitignore` izlenmeyen dosyaların otomatik eklenmesini önler; zaten izlenen dosyayı gizlemez, erişim kontrolü veya şifreleme sağlamaz. Yerel geçmiş başka diskte yedek değildir.
