import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_lab/main.dart';

class ProbeCompleter extends ImageStreamCompleter {}

void main() {
  test('full_and_sized_have_distinct_cache_keys', () async {
    final full = sampleProvider(sized: false);
    final sized = sampleProvider(sized: true);
    final fullKey = await full.obtainKey(ImageConfiguration.empty);
    final sizedKey = await sized.obtainKey(ImageConfiguration.empty);
    expect(full, isA<ExactAssetImage>());
    expect(sized, isA<ResizeImage>());
    expect(sizedKey, isNot(fullKey));
    expect(
      await sampleProvider(sized: true).obtainKey(ImageConfiguration.empty),
      sizedKey,
    );
  });

  test('close_removes_the_stream_listener', () {
    final completer = ProbeCompleter();
    final stream = ImageStream()..setCompleter(completer);
    final subscription = ImageSubscription(
      stream,
      ImageStreamListener((image, synchronousCall) => image.dispose()),
    );
    subscription.attach();
    expect(completer.hasListeners, isTrue);
    subscription.close();
    expect(completer.hasListeners, isFalse);
    subscription.close();
  });
}
