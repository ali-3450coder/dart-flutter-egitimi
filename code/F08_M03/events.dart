import 'dart:convert';

import 'failure.dart';
import 'lines.dart';

class Event {
  final String level;

  const Event(this.level);
}

Event parseEvent(List<int> bytes, int number) {
  if (bytes.length >= 3 &&
      bytes[0] == 239 &&
      bytes[1] == 187 &&
      bytes[2] == 191) {
    throw const InputFailure('ENCODING');
  }
  final String text;
  try {
    text = utf8.decode(bytes, allowMalformed: false);
  } on FormatException {
    throw const InputFailure('ENCODING');
  }
  final dynamic value;
  try {
    value = jsonDecode(text);
  } on FormatException {
    throw InputFailure('INVALID_RECORD', line: number);
  }
  if (value is! Map<String, dynamic> ||
      value.length != 2 ||
      !value.containsKey('level') ||
      !value.containsKey('message')) {
    throw InputFailure('INVALID_RECORD', line: number);
  }
  final level = value['level'];
  final message = value['message'];
  if (level is! String ||
      message is! String ||
      (level != 'info' && level != 'warning' && level != 'error')) {
    throw InputFailure('INVALID_RECORD', line: number);
  }
  var scalars = 0;
  for (final scalar in message.runes) {
    scalars++;
    if (scalar < 32 ||
        scalar == 127 ||
        (scalar >= 0xD800 && scalar <= 0xDFFF)) {
      throw InputFailure('INVALID_RECORD', line: number);
    }
  }
  if (scalars < 1 || scalars > 256) {
    throw InputFailure('INVALID_RECORD', line: number);
  }
  return Event(level);
}

Stream<Event> readEvents(Stream<List<int>> source) async* {
  var number = 0;
  await for (final bytes in frameLines(source)) {
    number++;
    yield parseEvent(bytes, number);
  }
}
