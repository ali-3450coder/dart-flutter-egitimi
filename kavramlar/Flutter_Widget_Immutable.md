# Widget ve immutable yapılandırma
İlk öğretim: [[F09_M03]]. · İlgili: [[Flutter_Immutable_Snapshot_ve_Build_Deltasi]] (immutable yapılandırma ilkesinin state snapshot düzeyinde tekrarı)

Widget arayüzün değişmez yapılandırma nesnesidir.
final alan yeniden atanamaz; final bir koleksiyonun içeriğini tek başına dondurmaz.
Yeni görünüm için yeni widget yapılandırması verilir. StatelessWidget build tekrar
çağrılabilir; “stateless” hiçbir zaman değişmeyen ekran anlamına gelmez.
runApp kökü Flutter görünümüne bağlar. Widget ile kalıcı ağaç ilişkisi F09_M04
konusudur; bu ileri modüle geçmeden mevcut yapılandırma aktarımını doğrula.
