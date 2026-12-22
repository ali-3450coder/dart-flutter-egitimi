# Küçük uygulama çözümü
TTL sözleşmesi 0 <= age < ttlMs'dir. age==ttlMs süresi dolmuş kabul edilir; başlangıç <= kullandığı için tam sınırda remote çağrısını atlar. Tek düzeltme <= yerine < kullanmaktır. Alt sınır age>=0 da kalmalıdır; geri alınmış saat cache'i fresh saymamalıdır.

TTL ürün kararıdır; evrensel1000ms yoktur. Alternatif <= politikası seçilebilir ama o zaman sözleşme ve kabul değişmelidir; bu görevde açık sınır < olarak verilmiştir. Bağımsız ödev çözümü burada yoktur.
