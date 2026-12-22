import 'package:flutter/material.dart';

void main() => runApp(const LayoutApp());

class LayoutApp extends StatelessWidget {
  const LayoutApp({this.tight = false, super.key});
  final bool tight;

  @override
  Widget build(BuildContext context) {
    final panel = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 120, maxWidth: 400),
      child: const SizedBox(
        width: 400,
        height: 80,
        child: ColoredBox(
          key: ValueKey('panel'),
          color: Colors.blue,
          child: Center(child: Text('Alan sınırı')),
        ),
      ),
    );
    return MaterialApp(
      home: Scaffold(
        body: tight ? SizedBox.expand(child: panel) : Center(child: panel),
      ),
    );
  }
}
