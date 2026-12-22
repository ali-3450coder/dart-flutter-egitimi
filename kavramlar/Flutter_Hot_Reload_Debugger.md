# Flutter hot reload, restart ve debugger

İlk öğretim: [[F09_M07]]. · İlgili: [[Hata_Ayiklama]] (genel hata ayıklama disiplininin Flutter debugger/hot reload aracına özel uygulaması)

Önkoşul: [[Flutter_State_Yasam_Dongusu]].
Hot reload yeni kodu yaşayan debug runtime'a yükler; State korunur,
main/initState yeniden çalışmaz. Hot restart uygulama belleğini yeni başlangıca
çevirir; kalıcı depolama silinmesi değildir. Native kodda tam stop/run gerekir.
Breakpoint çalışan kodu durdurur. Variables seçili çağrı frame'inin verisini gösterir;
step over/in/out yürütme kapsamını, resume normal devamı seçer. Tek satırda birden
çok durma konumu olabilir; henüz atanmamış değer görünmeyebilir.
M07'de gerçek tester compiler/VM reload ve restart, gerçek pause/step/locals;
ayrı web ekranında0→1 ölçülür. Widget pump veya web ekranı debugger kanıtı değildir.
