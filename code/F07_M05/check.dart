import 'dart:convert';
import 'dart:typed_data';

import '../../cozumler/F07_M05/main.dart' as solution;

void check(bool condition, String label) {
  if (!condition) throw StateError(label);
}

void mustReject(void Function() action, bool Function(Object) kind) {
  try {
    action();
  } catch (error) {
    if (kind(error)) return;
    rethrow;
  }
  throw StateError('beklenen ret yok');
}

bool same(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

void main(List<String> args) {
  if (args.contains('risk')) {
    for (final value in [-1, 65536]) {
      mustReject(() => solution.encodeCounter(value), (e) => e is RangeError);
    }
    final data = ByteData(2);
    for (final offset in [-1, 1, 2]) {
      mustReject(() => data.getUint16(offset), (e) => e is RangeError);
      mustReject(() => data.setUint16(offset, 1), (e) => e is RangeError);
    }
    mustReject(() => ByteData(0).getUint16(0), (e) => e is RangeError);
    final bytes = Uint8List(2);
    mustReject(
      () => Uint8List.view(bytes.buffer, 1, 2),
      (e) => e is RangeError,
    );
    mustReject(() => ByteData.sublistView(bytes, 2, 1), (e) => e is RangeError);
    for (final broken in <List<int>>[
      [255],
      [195],
      [240, 159, 152],
    ]) {
      final before = List<int>.of(broken);
      mustReject(
        () => utf8.decode(broken, allowMalformed: false),
        (e) => e is FormatException,
      );
      check(same(broken, before), 'decode girdi koruma');
    }
    check(utf8.decode([195], allowMalformed: true) == '�', 'kayıplı');
    print('risk: sınır, bozuk ve kesilmiş UTF8 reddi doğrulandı');
    return;
  }
  for (final value in [0, 255, 256, 4660, 65535]) {
    final encoded = solution.encodeCounter(value);
    check(encoded.length == 2, 'uzunluk');
    check(same(encoded, [value % 256, value ~/ 256]), 'bağımsız byte');
    check(
      ByteData.sublistView(encoded).getUint16(0, Endian.little) == value,
      'geri okuma',
    );
  }
  final data = ByteData(4);
  data.setUint16(0, 4660);
  data.setUint16(2, 4660, Endian.little);
  check(same(data.buffer.asUint8List(), [18, 52, 52, 18]), 'endian');
  check(data.getUint16(0, Endian.little) == 13330, 'ters okuma');
  final storage = Uint8List.fromList([170, 187, 18, 52, 204]);
  final part = Uint8List.view(storage.buffer, 2, 2);
  final view = ByteData.sublistView(part);
  final explicit = ByteData.view(part.buffer, part.offsetInBytes, 2);
  final copy = Uint8List.fromList(part);
  check(view.getUint16(0) == 4660 && explicit.getUint16(0) == 4660, 'offset');
  check(
    ByteData.view(part.buffer, 0, 2).getUint16(0) == 43707,
    'yanlış offset',
  );
  view.setUint8(0, 255);
  check(storage[2] == 255 && part[0] == 255 && copy[0] == 18, 'paylaşım');
  check(same(Uint8List.fromList([0, 255, 256, -1]), [0, 255, 0, 255]), 'alt8');
  check(utf8.encode('Ç😀').length == 6 && 'Ç😀'.length == 3, 'Unicode');
  check(utf8.decode([195, 135, 240, 159, 152, 128]) == 'Ç😀', 'UTF8');
  check(utf8.decode([]).isEmpty, 'boş metin');
  print('davranış: endian, görünüm, kopya ve küçük uygulama doğrulandı');
}
