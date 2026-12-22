import 'package:flutter/material.dart';

void main() => runApp(const NavigationApp());

class NavigationApp extends StatelessWidget {
  const NavigationApp({super.key});
  @override
  Widget build(BuildContext context) =>
      const MaterialApp(home: SelectionHome());
}

class SelectionHome extends StatefulWidget {
  const SelectionHome({super.key});
  @override
  State<SelectionHome> createState() => _SelectionHomeState();
}

class _SelectionHomeState extends State<SelectionHome> {
  String message = 'Henüz seçim yok';
  bool waiting = false;

  Future<void> openSelection() async {
    setState(() => waiting = true);
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (routeContext) => const ChoicePage()),
    );
    if (!mounted) return;
    setState(() {
      waiting = false;
      message = result == null ? 'Seçim iptal edildi' : 'Seçilen: $result';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rota laboratuvarı')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(message, key: const ValueKey('result')),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('open'),
            onPressed: waiting ? null : openSelection,
            child: const Text('Renk seç'),
          ),
          const Text('Geri dönmek seçim yapmadan çıkmaktır.'),
        ],
      ),
    ),
  );
}

class ChoicePage extends StatefulWidget {
  const ChoicePage({super.key});
  @override
  State<ChoicePage> createState() => _ChoicePageState();
}

class _ChoicePageState extends State<ChoicePage> {
  bool locked = false;
  String notice = 'Geri dönüş açık';

  @override
  Widget build(BuildContext context) => PopScope<String>(
    canPop: !locked,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) setState(() => notice = 'Önce kilidi aç');
    },
    child: Scaffold(
      appBar: AppBar(title: const Text('Renk seçimi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(notice),
            SwitchListTile(
              title: const Text('Geri dönüşü kilitle'),
              value: locked,
              onChanged: (value) => setState(() {
                locked = value;
                notice = value ? 'Geri dönüş kilitli' : 'Geri dönüş açık';
              }),
            ),
            FilledButton(
              key: const ValueKey('choose'),
              onPressed: locked
                  ? null
                  : () => Navigator.of(context).pop<String>('Mavi'),
              child: const Text('Maviyi seç ve dön'),
            ),
            TextButton(
              key: const ValueKey('cancel'),
              onPressed: () => Navigator.of(context).maybePop<String>(),
              child: const Text('Seçmeden geri iste'),
            ),
          ],
        ),
      ),
    ),
  );
}
