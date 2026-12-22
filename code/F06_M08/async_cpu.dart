Future<int> cpuJob(List<String> events) async {
  events.add('CPU başladı');
  var total = 0;
  for (var value = 1; value <= 1000; value++) {
    total += value;
  }
  events.add('CPU bitti');
  return total;
}

Future<void> main() async {
  final events = <String>[];
  final queued = Future<void>(() => events.add('kuyruktaki event'));
  final watch = Stopwatch();
  watch.start();
  final pending = cpuJob(events);
  events.add('çağrı döndü');
  final result = await pending;
  watch.stop();
  await queued;
  print(events);
  print('sonuç: $result; çalışıyor: ${watch.isRunning}');
  print('süre negatif değil: ${watch.elapsed.inMicroseconds >= 0}');
  watch.reset();
  print('reset: ${watch.elapsedMicroseconds}; çalışıyor: ${watch.isRunning}');
}
