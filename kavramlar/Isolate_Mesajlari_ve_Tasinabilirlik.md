# Isolate mesajları ve taşınabilirlik

İlk öğretim: [[F06_M07]]. Önce [[Stream_Donusumu_ve_Iptal]]. · İlgili: [[CPU_IO_ve_Olcum_Yontemi]] (isolate'a taşınan işin CPU-bound/I/O-bound ayrımı, ölçüm notunun önkoşuludur)

Isolate kendi global alanları/event loop'u bulunan yürütme bağlamıdır. async tek başına senkron hesabı başka isolate'a taşımaz. Isolate.run tek hesap ve Future sonucunu yönetir; spawn açık iş/protokol yönetimidir.

ReceivePort alıcı Stream, SendPort gönderme ucudur. SendPort gönderilebilir; ReceivePort gönderilemez. Aynı kodlu isolate'larda çoğu nesne taşınabilir ama bütün nesne grafiği kurala uymalıdır. Değiştirilebilir mesaj genellikle kopyalanır; immutable paylaşımı ve run çıkışında sahiplik aktarımı ortak değiştirilebilir state sağlamaz.

Örneğin int sonuç, iki elemanlı List hata, null çıkış farklı anlamlardır. onError/onExit spawn sırasında kurulur; yanıtsız çıkış da gözlenir. finally portu kapatır. kill void bir sonlanma isteğidir, temizlik finally garantisi değildir.

Flutter compute native'de ayrı isolate, web'de mevcut event loop kullanır. Bu yalnız teori köprüsüdür; dersin kanıtı Windows Dart VM konsoludur. Isolate OS güvenlik sandbox'ı değildir.
