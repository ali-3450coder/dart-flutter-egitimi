import 'src/engine_stub.dart'
    if (dart.library.io) 'src/engine_native.dart'
    if (dart.library.js_interop) 'src/engine_web.dart'
    as engine;

export 'src/engine_stub.dart'
    if (dart.library.io) 'src/engine_native.dart'
    if (dart.library.js_interop) 'src/engine_web.dart'
    show platformName;
export 'src/generated/schema.dart' show schemaVersion;

/// -1000000..1000000 aralığındaki int değerinin mutlak değerini verir.
/// Aralık dışında RangeError verir; girdiyi sınıra yuvarlamaz.
int magnitude(int value) {
  if (value < -1000000 || value > 1000000) {
    throw RangeError.range(value, -1000000, 1000000, 'value');
  }
  return engine.platformMagnitude(value);
}
