import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const ReleaseLab());

class ReleaseLab extends StatelessWidget {
  const ReleaseLab({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: ReleasePage());
  }
}

class ReleasePage extends StatefulWidget {
  const ReleasePage({super.key});

  @override
  State<ReleasePage> createState() => _ReleasePageState();
}

class _ReleasePageState extends State<ReleasePage> {
  static const _channel = MethodChannel('release_smoke_lab');
  bool? _saved;
  bool _busy = true;
  String _status = 'Kayıt yükleniyor';

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    try {
      final saved = await _channel.invokeMethod<bool>('read') ?? false;
      if (!mounted) return;
      setState(() {
        _saved = saved;
        _busy = false;
        _status = saved ? 'Kayıt diskte bulundu' : 'Henüz kayıt yok';
      });
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = 'Kayıt okunamadı';
      });
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    var saved = false;
    try {
      await _channel.invokeMethod<bool>('save');
      saved = true;
    } on PlatformException {
      // Kanal hatasında kaydı başarılı göstermiyoruz.
    }
    if (!mounted) return;
    setState(() {
      _saved = saved;
      _busy = false;
      _status = saved ? 'Kontrol kaydedildi' : 'Kayıt yazılamadı';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Release laboratuvarı')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(kReleaseMode ? 'Derleme: release' : 'Derleme: geliştirme'),
            Text(_status),
            FilledButton(
              onPressed: _busy || _saved != false ? null : _save,
              child: const Text('Kontrolü kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
