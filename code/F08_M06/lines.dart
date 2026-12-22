import 'failure.dart';

const maxLineBytes = 4096;
const maxFileBytes = 10485760;
const maxLines = 100000;

Stream<List<int>> frameLines(
  Stream<List<int>> source, {
  int lineLimit = maxLineBytes,
  int fileLimit = maxFileBytes,
  int linesLimit = maxLines,
}) async* {
  if (lineLimit < 1 || fileLimit < 1 || linesLimit < 1) {
    throw ArgumentError('limit pozitif olmalı');
  }
  var buffer = <int>[];
  var total = 0;
  var completed = 0;
  var pendingCR = false;
  await for (final chunk in source) {
    for (final byte in chunk) {
      total++;
      if (total > fileLimit || completed >= linesLimit) {
        throw const InputFailure('LIMIT');
      }
      if (pendingCR && byte != 10) {
        if (buffer.length >= lineLimit) throw const InputFailure('LIMIT');
        buffer.add(13);
        pendingCR = false;
      }
      if (byte == 10) {
        completed++;
        pendingCR = false;
        final complete = buffer;
        buffer = <int>[];
        yield complete;
      } else if (byte == 13) {
        pendingCR = true;
      } else {
        if (buffer.length >= lineLimit) throw const InputFailure('LIMIT');
        buffer.add(byte);
      }
    }
  }
  if (pendingCR) {
    if (buffer.length >= lineLimit) throw const InputFailure('LIMIT');
    buffer.add(13);
  }
  if (buffer.isNotEmpty) yield buffer;
}
