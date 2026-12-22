import 'package:flutter/material.dart';

// Uygulama gerçek hedefte başlar; test aynı girişe kontrollü servis verir.
void main() => startApp(() async {});

void startApp(Future<void> Function() save) {
  runApp(MaterialApp(home: SavePage(save: save)));
}

class SavePage extends StatefulWidget {
  const SavePage({super.key, required this.save});
  final Future<void> Function() save;

  @override
  State<SavePage> createState() => _SavePageState();
}

class _SavePageState extends State<SavePage> {
  bool busy = false;
  int count = 0;
  String message = 'Hazır';

  Future<void> submit() async {
    // Aynı frame içindeki ikinci dokunuşu da reddet.
    // Alıştırma: aynı frame içindeki tekrar çağrıyı engelle.
    setState(() {
      busy = true;
      message = 'Kaydediliyor';
    });
    try {
      await widget.save();
      if (!mounted) return;
      setState(() {
        count++;
        message = 'Kayıt alındı';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => message = 'Kayıt başarısız; tekrar dene');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cihaz akışı')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Kayıt: $count'),
            Text(message),
            ElevatedButton(
              key: const ValueKey('save'),
              onPressed: busy ? null : submit,
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
