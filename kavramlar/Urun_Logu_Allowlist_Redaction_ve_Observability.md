# Ürün logu, allowlist redaction ve observability

İlk öğretim: [[F15_M07]]. · İlgili: [[CI_Kalite_Kapisi_Artifact_ve_Coverage]] (redaction/şema disiplininin pipeline kalite kapısındaki karşılığı)

Log tek olayın kaydı, metric toplu ölçüm, trace bağlı işlem adımlarıdır. Sadece correlationId alanı eklemek dağıtık trace kurmaz. op-N bu örnekte yalnız ProductLog nesnesi içinde yereldir; yeniden başlatmada tekrar eder.

Redaction hassas veriyi çıkarma/maskelemedir; daha dar yaklaşım ham veriyi toplamadan sabit çıktı şeması kurmaktır. Unknown alanlar reddedilir; code kapalı liste, süre sınırlı sayı, ID içeride üretilir. Serbest message/header/stack/userInput toplanmaz. JSON encode gizlilik sağlamaz; regex bütün sırları tanımayı garanti etmez.

Metric cardinality sabit tutulur; userId/correlationId yeni anahtar yapılmaz. Sink3×160byte payload sınırı bütün süreç belleğinin veya önceden oluşturulan girdinin sınırı değildir. Debug kaydı da sır toplama izni değildir. Hostile exception.toString çağrılmaması gerçek fixture ile ölçülür; global Flutter/crash/sink ağ davranışı ayrıca kanıt gerektirir.
