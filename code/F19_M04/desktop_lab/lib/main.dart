import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const picker = MethodChannel('egitim/desktop_file');

void main() =>
    runApp(DesktopLab(pick: () => picker.invokeMethod<String>('pickFile')));

class DesktopLab extends StatefulWidget {
  const DesktopLab({super.key, required this.pick});

  final Future<String?> Function() pick;

  @override
  State<DesktopLab> createState() => _DesktopLabState();
}

class _DesktopLabState extends State<DesktopLab> {
  String message = 'Dosya seçilmedi';
  bool picking = false;

  Future<void> open() async {
    if (picking) return;
    setState(() => picking = true);
    String result;
    try {
      final name = await widget.pick();
      result = name == null ? 'Seçim iptal edildi' : 'Seçilen dosya: $name';
    } on PlatformException {
      result = 'Dosya seçici açılamadı';
    } on MissingPluginException {
      result = 'Dosya seçici bu ortamda kullanılamıyor';
    }
    if (!mounted) return;
    setState(() {
      message = result;
      picking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyO, control: true): open,
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            appBar: AppBar(title: const Text('Windows dosya laboratuvarı')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message),
                  ElevatedButton(
                    onPressed: picking ? null : open,
                    child: const Text('Dosya seç (Ctrl+O)'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
