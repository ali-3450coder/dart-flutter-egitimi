# F03_M02 — Çözüm gerekçesi

Önce [[F03_M02]] ödevini kendi kopyanda dene. value tekrar eklenen değer, count kalan tekrar sayısıdır. count sıfırda toplamanın etkisiz elemanı 0 döner. Her çağrı count değerini bir azaltır; value değişmez. Dönen alt toplama value eklenir. Negatif count kabul dışıdır ve -1 döner. Her iki girişin negatif olmaması ödev sözleşmesidir; value için bu çözüm çağıranın önkoşuluna güvenir.

multiplyLoop aynı hesabı biriktiriciyle yapar. Çözümdeki iki parametrenin sırası önemlidir: (7, 4) dört kez yedi ekler. Her iki yaklaşım count kadar adım kullanır; özyineleme bekleyen çağrılar tutar, döngü sabit sayıda yerel değişkenle ilerler. Üretimde yalnız çarpma gerekiyorsa * daha yalındır; bu ödevin amacı çağrı ve sonlanmayı kurmaktır.
