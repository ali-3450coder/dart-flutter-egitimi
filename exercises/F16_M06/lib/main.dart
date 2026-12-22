import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: ImageCachePage()));

ImageProvider<Object> sampleProvider({required bool sized}) {
  const source = ExactAssetImage('assets/sample.png');
  return ResizeImage.resizeIfNeeded(sized ? 256 : null, null, source);
}

class ImageSubscription {
  ImageSubscription(this.stream, this.listener);

  final ImageStream stream;
  final ImageStreamListener listener;
  bool attached = false;

  void attach() {
    if (attached) return;
    attached = true;
    stream.addListener(listener);
  }

  void close() {
    if (!attached) return;
    attached = false;
    // Alıştırma: dinleyicinin sahipliğini burada sonlandır.
  }
}

class ImageCachePage extends StatefulWidget {
  const ImageCachePage({super.key});

  @override
  State<ImageCachePage> createState() => _ImageCachePageState();
}

class _ImageCachePageState extends State<ImageCachePage> {
  final cache = PaintingBinding.instance.imageCache;
  ImageSubscription? subscription;
  Object? cacheKey;
  bool busy = false;
  bool evicted = false;
  int width = 0;
  int height = 0;
  String mode = '';
  String status = 'Hazır';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) record('initial', null);
    });
  }

  Future<void> load({required bool sized}) async {
    setState(() {
      busy = true;
      status = 'Çözülüyor';
      mode = sized ? 'sized' : 'full';
    });
    final provider = sampleProvider(sized: sized);
    const configuration = ImageConfiguration.empty;
    try {
      final key = await provider.obtainKey(configuration);
      if (!mounted) return;
      cacheKey = key;
      final stream = provider.resolve(configuration);
      final listener = ImageStreamListener((info, synchronousCall) {
        final decodedWidth = info.image.width;
        final decodedHeight = info.image.height;
        info.dispose();
        if (!mounted) return;
        setState(() {
          width = decodedWidth;
          height = decodedHeight;
          busy = false;
          status = 'Çözüldü: $width × $height';
        });
        record(mode, key);
      }, onError: (error, stackTrace) => showError());
      subscription = ImageSubscription(stream, listener)..attach();
    } catch (_) {
      if (mounted) showError();
    }
  }

  void showError() {
    subscription?.close();
    setState(() {
      subscription = null;
      cacheKey = null;
      busy = false;
      status = 'Görsel çözülemedi';
    });
  }

  void evictEntry() {
    final key = cacheKey!;
    cache.evict(key, includeLive: false);
    setState(() {
      evicted = true;
      status = 'Cache girdisi çıkarıldı';
    });
    record('${mode}_evicted', key);
  }

  void releaseImage() {
    final key = cacheKey!;
    subscription?.close();
    cache.evict(key, includeLive: false);
    setState(() {
      subscription = null;
      cacheKey = null;
      evicted = false;
      width = 0;
      height = 0;
      status = 'Dinleyici bırakıldı';
    });
    record('${mode}_released', key);
  }

  void record(String phase, Object? key) {
    if (!kProfileMode) return;
    final entry = key == null ? null : cache.statusForKey(key);
    debugPrint(
      'F16_M06_SNAPSHOT ${jsonEncode({'phase': phase, 'width': width, 'height': height, 'cacheBytes': cache.currentSizeBytes, 'cacheEntries': cache.currentSize, 'liveEntries': cache.liveImageCount, 'keepAlive': entry?.keepAlive ?? false, 'live': entry?.live ?? false})}',
    );
  }

  @override
  void dispose() {
    subscription?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canLoad = !busy && subscription == null;
    final canRelease = !busy && subscription != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Görsel bellek')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(status),
            Text('Cache baytı: ${cache.currentSizeBytes}'),
            Text('Canlı girdi: ${cache.liveImageCount}'),
            FilledButton(
              onPressed: canLoad ? () => load(sized: false) : null,
              child: const Text('Tam boyut'),
            ),
            FilledButton(
              onPressed: canLoad ? () => load(sized: true) : null,
              child: const Text('Ölçülü boyut'),
            ),
            FilledButton(
              onPressed: canRelease && !evicted ? evictEntry : null,
              child: const Text('Cache girdisini çıkar'),
            ),
            FilledButton(
              onPressed: canRelease ? releaseImage : null,
              child: const Text('Dinleyiciyi bırak'),
            ),
          ],
        ),
      ),
    );
  }
}
