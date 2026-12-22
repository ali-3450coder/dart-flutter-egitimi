import 'package:flutter/material.dart';

void main() => runApp(const FeedbackApp());

class FeedbackApp extends StatelessWidget {
  const FeedbackApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Geri bildirim laboratuvarı')),
        body: Center(
          child: FilledButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const FeedbackPage()),
            ),
            child: const Text('Laboratuvarı aç'),
          ),
        ),
      ),
    ),
  );
}

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});
  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  String status = 'Hazır';
  bool busy = false;

  Future<void> confirm() async {
    final answer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kaydı sil?'),
        content: const Text('Bu laboratuvar gerçek veri silmez.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() => status = answer == true ? 'Silme onaylandı' : 'İptal');
  }

  Future<void> choose() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Özet'),
              onTap: () => Navigator.of(sheetContext).pop('Özet'),
            ),
            ListTile(
              title: const Text('Liste'),
              onTap: () => Navigator.of(sheetContext).pop('Liste'),
            ),
            ListTile(
              title: const Text('Ayrıntı'),
              onTap: () => Navigator.of(sheetContext).pop('Ayrıntı'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    setState(() => status = choice ?? 'Seçim iptal');
  }

  Future<void> save({bool fail = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      status = 'Kaydediliyor';
    });
    try {
      await Future<void>.delayed(const Duration(seconds: 8));
      if (fail) throw StateError('Deneme hatası');
      if (!mounted) return;
      setState(() => status = 'Kaydedildi');
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Kayıt tamamlandı')));
    } catch (_) {
      if (!mounted) return;
      setState(() => status = 'Kayıt başarısız');
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Tekrar deneyin')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Geçici yüzeyler')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(status, key: const ValueKey('status')),
        FilledButton(onPressed: confirm, child: const Text('Onay sor')),
        OutlinedButton(onPressed: choose, child: const Text('Görünüm seç')),
        FilledButton(
          onPressed: busy ? null : save,
          child: const Text('Kaydet'),
        ),
        OutlinedButton(
          onPressed: busy ? null : () => save(fail: true),
          child: const Text('Hatalı kayıt dene'),
        ),
      ],
    ),
  );
}
