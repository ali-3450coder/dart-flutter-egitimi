# GridCell çözümü

Eşitlik iki koordinata dayanır. other is GridCell kontrolü farklı türde alan okumayı engeller. Hash aynı iki koordinattan aynı sırayla üretilir; eşit hücreler Set içinde tek değere düşer. Sayısal hash çıktısı sabitlenmez. identityHashCode kimlik karmasıdır: değer eşitliğine geçip hashCode'u kimlik tabanlı bırakmak tutarsız olur.

Alternatif model bir uygulama kimliğine göre eşitlik seçebilir; o durumda hem eşitlik hem hash yalnız aynı kimliğe dayanmalıdır. Bu görev koordinat değerini modellediği için kimlik seçilmez. Bağımsız ödevin çözümü verilmez.
