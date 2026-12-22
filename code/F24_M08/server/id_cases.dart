import 'policy.dart';

void main() {
  final cases = <String?>[
    null,
    '',
    'demo-1',
    'a' * 24,
    'a' * 25,
    'Demo-1',
    'çay-1',
    'demo-1\n',
    '---',
  ];
  for (final value in cases) {
    final shown = value == null ? 'null' : '"${value.replaceAll('\n', r'\n')}"';
    print('$shown -> ${readRequestId(value) ?? 'invalid'}');
  }
}
