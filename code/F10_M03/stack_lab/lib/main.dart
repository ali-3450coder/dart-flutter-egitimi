import 'package:flutter/material.dart';

void main() => runApp(const StackApp());

class StackApp extends StatefulWidget {
  const StackApp({super.key});
  @override
  State<StackApp> createState() => _StackAppState();
}

class _StackAppState extends State<StackApp> {
  bool clipped = true;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(clipped ? 'Kırpma açık' : 'Kırpma kapalı'),
              SizedBox(
                width: 240,
                height: 160,
                child: LayerPanel(clipped: clipped),
              ),
              const SizedBox(height: 40),
              TextButton(
                onPressed: () => setState(() => clipped = !clipped),
                child: const Text('Kırpmayı değiştir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LayerPanel extends StatelessWidget {
  const LayerPanel({this.clipped = true, super.key});
  final bool clipped;
  @override
  Widget build(BuildContext context) {
    return Stack(
      key: const ValueKey('stack'),
      fit: StackFit.loose,
      alignment: Alignment.center,
      clipBehavior: clipped ? Clip.hardEdge : Clip.none,
      children: [
        const SizedBox(
          width: 240,
          height: 160,
          child: ColoredBox(color: Colors.blue),
        ),
        const Align(
          alignment: Alignment.bottomRight,
          child: SizedBox(
            width: 80,
            height: 40,
            child: ColoredBox(key: ValueKey('aligned'), color: Colors.green),
          ),
        ),
        const Positioned(
          left: 20,
          right: 20,
          top: 10,
          height: 30,
          child: ColoredBox(key: ValueKey('strip'), color: Colors.amber),
        ),
        const Positioned(
          right: -20,
          bottom: -20,
          width: 60,
          height: 60,
          child: ColoredBox(
            key: ValueKey('badge'),
            color: Colors.red,
            child: Center(child: Text('Rozet')),
          ),
        ),
      ],
    );
  }
}
