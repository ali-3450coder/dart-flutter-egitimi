import 'dart:io';

import 'main.dart';

void main() {
  var passed = true;
  final input = {
    'token': 'DEMO_TOKEN',
    'city': 'İzmir',
    'email': 'ogrenci@example.test',
    'nickname': 'Öğrenci',
  };
  final output = publicSummary(input);
  passed = passed && output.toString() == '{nickname: Öğrenci, city: İzmir}';
  passed = passed && input.length == 4 && input['token'] == 'DEMO_TOKEN';
  output['nickname'] = 'changed';
  passed = passed && input['nickname'] == 'Öğrenci';
  passed = passed && publicSummary({}).isEmpty;
  passed = passed && publicSummary({'email': 'x', 'token': ''}).isEmpty;
  passed = passed && publicSummary({'city': ''}).toString() == '{city: }';
  for (final key in ['Email', 'password', 'extra']) {
    try {
      publicSummary({key: 'SECRET'});
      passed = false;
    } on ArgumentError catch (error) {
      passed = passed && error.message == 'unknown field';
    }
  }
  if (passed) {
    print('GREEN: allowlist/copy/order/unknown/privacy');
  } else {
    print('RED: allowlist/copy/order/unknown/privacy');
    exitCode = 1;
  }
}
