import 'resource.dart';

void main() {
  final invalid = [
    '',
    '{"id":',
    'null',
    '{"id":4}',
    '{"id":""}',
    '{"id":"status"}',
    '{"id":"Guide"}',
    '{"id":"other"}',
    '{"id":"guide","extra":true}',
    '{"id":"guide"}${' '.padRight(27)}',
  ];
  for (var index = 0; index < invalid.length; index++) {
    if (selectResource(invalid[index]) != null) {
      throw StateError('Beklenmeyen kaynak. Vaka ${index + 1}');
    }
  }
  print('INVALID_INPUT_REJECTED');
}
