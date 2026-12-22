import 'package:flutter/material.dart';

// Yalnız laboratuvar: debugger aynı State'e erişebilsin.
DebugPanelState? debugPanel;

void main() {
  debugPrint('LAB main');
  runApp(const DebugApp());
}

class DebugApp extends StatelessWidget {
  const DebugApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: DebugPanel());
  }
}

class DebugPanel extends StatefulWidget {
  const DebugPanel({super.key});

  @override
  State<DebugPanel> createState() => DebugPanelState();
}

class DebugPanelState extends State<DebugPanel> {
  int count = 0;
  late final int seed;
  String get version => 'Sürüm A';

  @override
  void initState() {
    super.initState();
    seed = 10;
    debugPanel = this;
    debugPrint('LAB initState seed=$seed');
  }

  void increment() {
    final before = count;
    final after = before + 0;
    setState(() {
      count = after;
    });
  }

  @override
  void dispose() {
    debugPanel = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hata ayıklama laboratuvarı')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(version),
            Text('Başlangıç: $seed'),
            Text('Sayaç: $count'),
            ElevatedButton(onPressed: increment, child: const Text('Artır')),
          ],
        ),
      ),
    );
  }
}
