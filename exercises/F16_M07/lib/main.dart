import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MaterialApp(home: BridgePage()));

class BridgeApi {
  const BridgeApi();

  static const methods = MethodChannel('egitim/f16_m07/methods');
  static const events = EventChannel('egitim/f16_m07/events');

  Future<int> doubleValue(int value) async {
    final reply = await methods.invokeMethod<int>('double', {'value': value});
    if (reply == null) throw StateError('Platform sonucu boş');
    return reply;
  }

  Stream<int> ticks() => events.receiveBroadcastStream().cast<int>();
}

typedef NativeValue = Void Function(Int32);
typedef NativeApply = Int32 Function(
  Int32,
  Pointer<NativeFunction<NativeValue>>,
);
typedef DartApply = int Function(int, Pointer<NativeFunction<NativeValue>>);

int applyNative(int value, void Function(int) onValue) {
  if (!Platform.isAndroid)
    throw UnsupportedError('Android kütüphanesi gerekli');
  RangeError.checkValueInInterval(value, 0, 1000, 'value');
  final library = DynamicLibrary.open('libbridge_math.so');
  final apply = library.lookupFunction<NativeApply, DartApply>('lab_apply');
  final callback = NativeCallable<NativeValue>.isolateLocal(onValue);
  try {
    return apply(value, callback.nativeFunction);
  } finally {
    callback.close();
  }
}

class BridgePage extends StatefulWidget {
  const BridgePage({super.key, this.api = const BridgeApi()});

  final BridgeApi api;

  @override
  State<BridgePage> createState() => _BridgePageState();
}

class _BridgePageState extends State<BridgePage> {
  StreamSubscription<int>? subscription;
  bool stopping = false;
  String status = 'Hazır';
  int count = 0;

  void record(String phase, [Map<String, Object?> values = const {}]) {
    if (kProfileMode) {
      debugPrint('F16_M07_APP ${jsonEncode({'phase': phase, ...values})}');
    }
  }

  Future<void> callMethod(int value) async {
    try {
      final result = await widget.api.doubleValue(value);
      if (!mounted) return;
      setState(() => status = 'Kotlin sonucu: $result');
      record('method_ok', {'value': value, 'result': result});
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => status = 'Platform hatası: ${error.code}');
      record('method_error', {'value': value, 'code': error.code});
    } catch (_) {
      if (mounted) setState(() => status = 'Platform çağrısı başarısız');
    }
  }

  void callFfi() {
    try {
      int? notified;
      final result = applyNative(5, (value) => notified = value);
      setState(() => status = 'C sonucu: $result / callback: $notified');
      record('ffi_ok', {'result': result, 'callback': notified});
    } catch (_) {
      setState(() => status = 'C kütüphanesi çalışmadı');
    }
  }

  void startEvents() {
    setState(() {
      count = 0;
      status = 'Dinleyici açık';
      subscription = widget.api.ticks().listen(
        (value) {
          if (!mounted || stopping) return;
          setState(() => count = value);
          record('event', {'value': value});
        },
        onError: (Object error) {
          if (mounted) setState(() => status = 'Olay akışı hatası');
        },
      );
    });
    record('start');
  }

  Future<void> stopEvents() async {
    final active = subscription;
    if (active == null) return;
    setState(() => stopping = true);
    try {
      await Future<void>.value(); // Alıştırma: etkin aboneliği burada kapat.
      if (!mounted) return;
      setState(() => status = 'Dinleyici kapalı');
      record('stop', {'value': count});
    } catch (_) {
      if (mounted) setState(() => status = 'Dinleyici kapatılamadı');
    } finally {
      if (mounted) {
        setState(() {
          subscription = null;
          stopping = false;
        });
      }
    }
  }

  @override
  void dispose() {
    unawaited(subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Platform köprüsü')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(status),
            Text('Olay: $count'),
            FilledButton(
              onPressed: () => callMethod(7),
              child: const Text('Kotlin çağrısı'),
            ),
            FilledButton(
              onPressed: () => callMethod(-1),
              child: const Text('Geçersiz değer'),
            ),
            FilledButton(onPressed: callFfi, child: const Text('C çağrısı')),
            FilledButton(
              onPressed: subscription == null ? startEvents : null,
              child: const Text('Olayları başlat'),
            ),
            FilledButton(
              onPressed: subscription != null && !stopping ? stopEvents : null,
              child: const Text('Olayları durdur'),
            ),
          ],
        ),
      ),
    );
  }
}
