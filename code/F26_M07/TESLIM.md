# Sentinel Desk yerel kaynak teslimi

## İşletim

Windows, kurulu Dart/Flutter ve Python 3 gerekir. Önbellek hazır olduğunda bu dizinde `python -X utf8 -B flutter_check.py pubget`, ardından `analyze` ve `test` modlarını çalıştır. Test, Dart servisini rastgele döngü portunda açar ve bitimde durdurur. Elle deneme için app dizininde `dart run bin/server.dart 8765` komutuyla sunucuyu açık tut. Flutter hedefi hazırsa aynı app dizininde platform runner'ı olan kopyadan uygulamayı çalıştır. Dart define `SENTINEL_PORT` farklı portu seçer. Bu kaynak paketinde Windows runner ve release binary yoktur.

## Test matrisi

| Katman | Kanıt |
|---|---|
| Birim | Yinelenen/görünmez kaynak kimliği reddedilir. |
| Widget | Açıklama, kaynak satırı ve erişilemiyor görünümü sınanır. |
| HTTP entegrasyonu | Yetkisiz istek 403, izinli ilk istek 503 ve sonraki 200. Yalnız izinli olay kimlikleri ve doğrulanmış kaynak görünür. Ham detay dış gövdeye gelmez. |
| İşletim | Geçici port seçilir, beklenen sabit durum satırları karşılaştırılır. |
| Performans | F26_M06 yerel mikro ölçümünün çıktısı ayrı kayıttır. Bu çalıştırma ağ gecikmesi ölçmez. |

Bağımlılıklar Flutter ve flutter_test SDK paketleri, Dart ve Python standart kütüphanesiyle sınırlıdır. Paket sürümleri `app/pubspec.lock` içindedir. Dağıtıma geçilirse SDK ve paket lisans bildirimleri korunur. Yerel sabit oturum kimliği yalnız laboratuvar içindir. Üretim oturumu, kalıcı veri ve gerçek erişim kodu yoktur.

## Sentetik olay raporu

- Vaka SD-DEMO-01. Yerel bakım özeti ilk çağrıda gösterilemedi.
- Gözlem. Beklenen işlem kaydında 503, ardından 200 yer alır. 403 ayrı yetkilendirme vakasıdır ve tekrar denenmez.
- Etki. İstemci en fazla bir ek deneme yapar. Sonuç geldiyse kullanıcı kaynak kimliğini görür. Gelmezse erişilemiyor durumu görünür.
- Neden. Test sunucusunun ilk yetkili yanıtı sabit geçici hizmet durumu üretir. Bu mekanizma gerçek olay nedeni değildir.
- Doğrulama. Temiz servisle test çalıştırılır ve yalnız sabit durumlar kaydedilir. Gerçek kullanıcı verisi, kimlik bilgisi ve ham olay metni rapora girmez.
