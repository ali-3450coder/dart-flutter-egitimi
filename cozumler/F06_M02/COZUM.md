# F06_M02 — Çözüm gerekçesi

main.dart, [[F06_M02]] bağımsız ödevinin ayrı çözümüdür. readScore int.parse ve aralık denetimini then callback'inde yapar; throw yeni Future'ın hatası olur. catchError yalnız FormatException için int 0 döndürür. RangeError test tarafından reddedilip sonraki then onError'a ulaşır; bu gözlem void başarıya döndürdüğü için üç senaryo da sürdürülebilir. whenComplete her denemenin sonunda loglar. Her showScore Future'ı return edildiğinden üç çağrı sırayla ilerler.

Alternatif: tüm hataları tek onError içinde türüne göre ayırmak mümkündür; burada filtre ve aşağı geçirme becerisi görünür tutuldu. Üretim uygulamasında 0 yedeğinin anlamı ayrıca iş sözleşmesiyle belirlenmelidir.

Bu dizinde `dart main.dart`: Puan: 42 / Deneme bitti / Puan: 0 / Deneme bitti / Reddedildi: RangeError / Deneme bitti; exit 0. Öğrenci sabit exercises yerine kendi ogrenci/calisma/F06_M02 kopyasında çalışır.
