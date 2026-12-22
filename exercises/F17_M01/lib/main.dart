import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MaterialApp(home: BuildPage()));

class AndroidBuildInfo {
  const AndroidBuildInfo(
    this.applicationId,
    this.namespace,
    this.targetSdk,
    this.runtimeSdk,
  );

  final String applicationId;
  final String namespace;
  final int targetSdk;
  final int runtimeSdk;
}

class BuildApi {
  const BuildApi();

  static const channel = MethodChannel('egitim/f17_m01/build');

  Future<AndroidBuildInfo> read() async {
    final data = await channel.invokeMapMethod<String, Object?>('read');
    if (data == null) throw StateError('Android yapı bilgisi gelmedi');
    return AndroidBuildInfo(
      data['applicationId'] as String,
      data['namespace'] as String,
      data['targetSdk'] as int,
      data['runtimeSdk'] as int,
    );
  }
}

class BuildPage extends StatefulWidget {
  const BuildPage({super.key});

  @override
  State<BuildPage> createState() => _BuildPageState();
}

class _BuildPageState extends State<BuildPage> {
  late final info = const BuildApi().read();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gradle laboratuvarı')),
      body: Center(
        child: FutureBuilder<AndroidBuildInfo>(
          future: info,
          builder: (context, snapshot) {
            if (snapshot.hasError)
              return const Text('Android yapı bilgisi okunamadı');
            final value = snapshot.data;
            if (value == null) return const CircularProgressIndicator();
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Uygulama: ${value.applicationId}'),
                Text('Kotlin: ${value.namespace}'),
                Text('Hedef SDK: ${value.targetSdk}'),
                Text('Cihaz API: ${value.runtimeSdk}'),
              ],
            );
          },
        ),
      ),
    );
  }
}
