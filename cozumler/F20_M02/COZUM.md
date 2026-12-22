# F20_M02 — Çözüm

A vakasında önce araç zincirini ve derleme logunu incele. GTK geliştirme metadatasını sorgulayabilmek için `pkg-config` gerekir. B vakasında tam bundle'ı taşı ve `lib/` ile `data/` içeriğini karşılaştır. C vakasında hedef dağıtımdaki çalışma zamanı paketini belirle. D vakasında gerçek pencerede küçük bir etkileşim yap ve görünür sonucu kaydet.

Bağımsız ödev için önce x64 derleme logunu ve hedef dağıtım sürümünü kaydet. `data/` eksikse derleme logunda çıkan asıl bundle ile taşınan kopyayı karşılaştır. Tam kopyayı alıp hedefte kendi dosyan için `ldd` kontrolü yap. Ardından binary dosyasını doğrudan aç ve sayaç etkileşimini ölç. Doğrudan binary çalıştırmak, dağıtılmış release kopyasını sınar. Geliştirme sırasında `flutter run -d linux` daha hızlı yineleme sağlar. Host yoksa eksik ölçümü ve gereken ortamı bildir.
