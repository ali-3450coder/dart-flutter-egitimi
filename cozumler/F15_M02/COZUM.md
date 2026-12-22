# F15_M02 küçük uygulama çözümü

Lease.valid, `now().isBefore(deadline)` olmalıdır: tam sınırda geçersizdir. Sistem DateTime.now çağrısı yerleştirmek enjekte edilmiş sabit saati atlar; tarih geçince testin anlamını bozar. `_timer.cancel` bir Timer callback'ini iptal eder; başlamış write Future'ını iptal etmez. `_generation` eski sonucu görünüm durumuna kabul etmemeyi sağlar, dış yazmayı geri almaz. Bağımsız ödev çözümü verilmez.
