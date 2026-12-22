# Enjekte saat ve kontrollü asenkron zaman

İlk öğretim [[F15_M02]]. · İlgili: [[Widget_Finder_Gesture_ve_Frame]] (sanal zaman kontrolünün frame/pump döngüsünde kullanımı)

Tarih okuma (clock), Timer zamanı (scheduler) ve dış Future tamamlanması ayrı bağımlılıklardır. DateTime Function() ile test saati enjekte edilebilir. fake_async Timer/microtask işlerini kontrol eder; doğrudan DateTime.now/Stopwatch sanallaşmaz. elapse sanal zamanı ilerletir; flushMicrotasks süre ilerletmeden microtask kuyruğunu işler. Completer dış sonucun ne zaman ve nasıl biteceğini seçtirir.

Generation kapısı eski sonucu state'e kabul etmeyebilir; dış işi iptal veya geri alma sağlamaz. Dispose bekleyen timerı iptal etmeli, uçuşta sonuçtan sonra notify yapmamalıdır. Widget testleri zaten fake async bağlamındadır; ayrıca nested fakeAsync kullanılmaz. Gerçek thread/ağ/OS sonucu sanal zamanla üretilmez.

Bağlantılar [[F15_M01]] test sınırları, [[F12_M05]] DI/test doubles, [[F14_M09]] eski session sonucu ve enjekte saat.
