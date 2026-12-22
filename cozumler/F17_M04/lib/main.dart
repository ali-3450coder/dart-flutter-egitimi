import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const NetworkStorageLab());

class NetworkStorageLab extends StatelessWidget {
  const NetworkStorageLab({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: LabPage());
  }
}

class LabPage extends StatefulWidget {
  const LabPage({super.key});

  @override
  State<LabPage> createState() => _LabPageState();
}

class _LabPageState extends State<LabPage> {
  static const _platform = MethodChannel('network_storage_lab');
  String _status = 'Bir işlem seç';
  bool _busy = false;

  Future<void> _run(String method) async {
    setState(() => _busy = true);
    String status;
    try {
      final value = await _platform.invokeMethod<String>(method);
      status = switch (method) {
        'fetchAndSave' => 'Ağdan alındı ve kaydedildi: $value',
        'read' => value == null ? 'Kayıt yok' : 'Diskten okundu: $value',
        _ => 'Bilinmeyen işlem',
      };
    } on PlatformException catch (error) {
      status = error.code == 'cleartext_blocked'
          ? 'HTTP Android ilkesiyle engellendi'
          : 'İşlem başarısız: ${error.code}';
    }
    if (!mounted) return;
    setState(() {
      _status = status;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ağ ve depolama laboratuvarı')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_status),
            FilledButton(
              onPressed: _busy ? null : () => _run('fetchAndSave'),
              child: const Text('Yerel HTTP kaynağını al'),
            ),
            OutlinedButton(
              onPressed: _busy ? null : () => _run('read'),
              child: const Text('Özel kaydı oku'),
            ),
          ],
        ),
      ),
    );
  }
}
