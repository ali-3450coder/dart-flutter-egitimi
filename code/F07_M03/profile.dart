import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:isolate';

import 'workload.dart';

Future<void> main() async {
  final info = await Service.getInfo();
  final base = info.serverUri;
  if (base == null)
    throw StateError(
      'VM service etkin değil: --enable-vm-service=0 --profiler kullan',
    );
  final isolateId = Service.getIsolateId(Isolate.current);
  if (isolateId == null) throw StateError('service isolate kimliği yok');
  final client = HttpClient();
  Future<Map<String, dynamic>> call(
    String method, [
    Map<String, String> parameters = const {},
  ]) async {
    final uri = base
        .resolve(method)
        .replace(queryParameters: {'isolateId': isolateId, ...parameters});
    final response = await (await client.getUrl(uri)).close();
    if (response.statusCode != 200) throw StateError('VM HTTP hatası');
    final message = jsonDecode(
      await utf8.decoder.bind(response).join(),
    ) as Map<String, dynamic>;
    if (message.containsKey('error'))
      throw StateError('VM RPC hatası: $message');
    return message['result'] as Map<String, dynamic>;
  }

  try {
    for (var i = 0; i < 2; i++) {
      if (repeatedScan(10000) != 4796130000) throw StateError('ısınma yanlış');
    }
    await call('clearCpuSamples');
    final start = Timeline.now;
    final result = repeatedScan(100000);
    final end = Timeline.now;
    if (result != 47961300000) throw StateError('profil sonucu yanlış');
    final data = await call('getCpuSamples', {
      'timeOriginMicros': '$start',
      'timeExtentMicros': '${end - start}',
    });
    final output = Directory.fromUri(Platform.script.resolve('.dart_tool/'));
    await output.create(recursive: true);
    await File.fromUri(output.uri.resolve('profile.json'))
        .writeAsString(jsonEncode(data));
    print('profil kaydedildi; sonuç: $result');
  } finally {
    client.close(force: true);
  }
}
