# F00_M04 — Küçük uygulamanın çözüm gerekçesi

Kaynak main.dart, [[F00_M04]] E04 ile aynıdır; yeni Dart yapısı yoktur. Kaynağı değiştirmek gerekmez, hedef yürütmeyi izlemektir.

Dördüncü satıra gelene kadar iki önceki print tamamlanır. Durma noktasında Bitis henüz yazılmamıştır. Step Over bu çağrıyı çalıştırınca Bitis eklenir. Bu, öğrenci GUI uygulaması için kabul beklentisidir; E04 için ayrıca kaydedilmiş GUI oturumu yoktur. Normal CLI koşumundaki üç satırlık çıktıyı `verify.py behavior` doğrular.

Alternatif olarak üçüncü satıra durma noktası konursa yalnız ilk print tamamlanmıştır; doğru gözlem seçtiğin satıra bağlıdır. DevTools'ta durma noktasını ve Step Over adımını kendin dene. Bağımsız ödevin hazır çözümü verilmez.
