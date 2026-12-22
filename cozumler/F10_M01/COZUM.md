# Çözüm gerekçesi

maxWidth 400 yerine 240 olmalıdır. Center bu örnekte gelen maksimum sınırları korur, minimum sınırları sıfıra indirerek çocuğa gevşek kısıt verir; ConstrainedBox gelen üst sınırla ek sınırı birleştirir. 200 genişlikte panel 200, 800 genişlikte 240 olur. SizedBox width isteği izin verilen aralığı aşamaz. Alternatif: yalnız sabit genişlik gerekiyorsa Center altında SizedBox(width: 240) yeterlidir; min/max sözleşmesini göstermek için burada ConstrainedBox seçildi. Bağımsız ödevin çözümü verilmez.
