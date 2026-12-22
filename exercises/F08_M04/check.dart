import 'dart:io';

import 'main.dart';

Future<void> main() async {
  Future<bool> check(
    Stream<int?> source,
    int code,
    String output,
    String error,
  ) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final actual = await execute(source, out: out.write, err: err.write);
    return actual == code &&
        out.toString() == output &&
        err.toString() == error;
  }

  Stream<int?> failed() async* {
    yield 2;
    yield null;
    throw const FormatException('secret');
  }

  final results = [
    await check(
      Stream.fromIterable([2, null, 4]),
      1,
      '{"accepted":2,"rejected":1,"total":6}\n',
      'INVALID item=2\n',
    ),
    await check(
      Stream.fromIterable([null, 0, 10, null, 3]),
      1,
      '{"accepted":1,"rejected":4,"total":3}\n',
      'INVALID item=1\nINVALID item=2\nTRUNCATED\n',
    ),
    await check(
      const Stream<int?>.empty(),
      0,
      '{"accepted":0,"rejected":0,"total":0}\n',
      '',
    ),
    await check(
      Stream.fromIterable([1, 9]),
      0,
      '{"accepted":2,"rejected":0,"total":10}\n',
      '',
    ),
    await check(failed(), 3, '', 'INVALID item=2\nSOURCE\n'),
    await check(Stream<int?>.error(StateError('secret')), 3, '', 'INTERNAL\n'),
  ];
  if (results.every((value) => value)) {
    print('GREEN: partial/total/diagnostic/fatal');
  } else {
    print('RED: partial/total/diagnostic/fatal');
    exitCode = 1;
  }
}
