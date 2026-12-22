import 'dart:async';
import 'dart:convert';

// Ürün kaydına yalnız bu sözleşmenin ürettiği alanlar ulaşır.
class ProductLog {
  static const maxLines = 3;
  static const maxLineBytes = 160;
  static const codes = {'timeout', 'unexpected'};
  final List<String> _lines = [];
  final Map<String, int> _counts = {'timeout': 0, 'unexpected': 0};
  int _sequence = 0;
  int _rejected = 0;
  int _dropped = 0;

  List<String> get lines => List.unmodifiable(_lines);
  Map<String, int> get metrics => Map.unmodifiable({
    ..._counts,
    'rejected': _rejected,
    'dropped': _dropped,
  });

  bool reportFailure(Object error, int latencyMs) {
    // İstisnanın message/toString/stack içeriği okunmaz.
    final code = error is TimeoutException ? 'timeout' : 'unexpected';
    return recordFailure({'code': code, 'latencyMs': latencyMs});
  }

  bool recordFailure(Map<String, Object?> fields) {
    // correlationId bile çağırandan alınmaz: içeride üretilir.
    if (fields.length != 2 ||
        fields.keys.any((key) => key != 'code' && key != 'latencyMs')) {
      _rejected++;
      return false;
    }
    final code = fields['code'];
    final latency = fields['latencyMs'];
    if (code is! String ||
        !codes.contains(code) ||
        latency is! int ||
        latency < 0 ||
        latency > 60000) {
      _rejected++;
      return false;
    }
    _counts[code] = _counts[code]! + 1;
    if (_lines.length >= maxLines) {
      _dropped++;
      return false;
    }
    final line = jsonEncode({
      'event': 'save_failed',
      'code': code,
      'correlationId': 'op-${++_sequence}',
      'latencyBucket': latency < 1000 ? 'fast' : 'slow',
    });
    if (utf8.encode(line).length > maxLineBytes) {
      _dropped++;
      return false;
    }
    _lines.add(line);
    return true;
  }
}
