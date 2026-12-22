# Kaynak ömrü ve staging

İlk öğretim: [[F05_M06]]. · İlgili: [[Git_Yerel_Gecmis]] (staging/rename sırası, git'in index/staging alanıyla aynı adı taşıyan ayrı bir katmandır)

File yol başvurusu, RandomAccessFile edinilmiş açık kaynaktır. Edinme başarısızsa close yok; kullanma hatası varsa finally close'u dener. Close hata verirse birincil kullanma hatasını maskelememek için bilinçli öncelik ve ikincil rapor gerekir.

Doğrulama → özel staging ayırma → write → flush → close → rename sırası, commit öncesi hata durumunda hedefi erken kısaltmayı önler. Finally byte'ları geri almaz; staging/rename tek başına atomic/durable/crash-safe transaction garantisi vermez. Cleanup başarısızsa kalıntı görünür ve raporlu kalmalıdır. [[Dosya_Yolu_ve_Guvenli_Sinir]], [[UTF8_JSON_CSV_Katmanlari]].
