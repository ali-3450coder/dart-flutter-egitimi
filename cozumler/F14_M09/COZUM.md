# F14_M09 — Taze kayıt kararı

Başlangıç canUseFresh false döndürür: her okuma servera gider. Veri güvenliği gevşetilmez, fakat fresh-hit kabulü geçmez. Doğru karar yalnız exact fixture policy private,max-age=10 ve now()-entry.validated<10 birlikte sağlanırsa true olmasıdır. Kaynakta header String'i boşluklarıyla private, max-age=10 biçimindedir. Tam 10 saniyede stale sayılıp revalidation yapılır. no-cache kaydı, yaşı 0 bile olsa ağa sorulmalıdır.

Sadece yaş kontrolü no-cache kuralını bozar; sadece policy kontrolü süresi bitmiş veriyi fresh sayar. Bu dizindeki kaynaklar tam referanstır. Alternatif tüm okumaları revalidate etmektir; doğru olabilir ama bu dersin freshness optimizasyonunu ve HTTP sayacı kabulünü sağlamaz. Bağımsız politika/phase kabul görevinin çözümü verilmez.
