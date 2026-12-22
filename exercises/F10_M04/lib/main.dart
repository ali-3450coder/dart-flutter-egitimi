import 'package:flutter/material.dart';

void main() => runApp(const SpacingApp());

class SpacingApp extends StatefulWidget {
  const SpacingApp({super.key});

  @override
  State<SpacingApp> createState() => _SpacingAppState();
}

class _SpacingAppState extends State<SpacingApp> {
  bool spacious = false;

  @override
  Widget build(BuildContext context) {
    final inset = spacious ? 24.0 : 16.0;
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(spacious ? 'İç boşluk 24' : 'İç boşluk 16'),
              InsetTile(
                inset: inset,
                child: const SizedBox(
                  key: ValueKey('content'),
                  width: 80,
                  height: 40,
                  child: ColoredBox(color: Colors.amber),
                ),
              ),
              const Text('Container ile aynı geometri'),
              ColoredBox(
                color: Colors.grey,
                child: Container(
                  key: const ValueKey('container'),
                  margin: const EdgeInsets.all(8),
                  padding: EdgeInsets.all(inset),
                  color: Colors.blue,
                  child: const SizedBox(
                    key: ValueKey('containerContent'),
                    width: 80,
                    height: 40,
                    child: ColoredBox(color: Colors.amber),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => spacious = !spacious),
                child: const Text('İç boşluğu değiştir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InsetTile extends StatelessWidget {
  const InsetTile({required this.child, this.inset = 16, super.key});

  final Widget child;
  final double inset;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      key: const ValueKey('outer'),
      color: Colors.grey,
      child: Padding(
        padding: const EdgeInsets.all(0),
        child: ColoredBox(
          key: const ValueKey('body'),
          color: Colors.blue,
          child: Padding(padding: EdgeInsets.all(inset), child: child),
        ),
      ),
    );
  }
}
