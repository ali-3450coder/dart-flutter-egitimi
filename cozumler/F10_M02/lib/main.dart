import 'package:flutter/material.dart';

void main() => runApp(const FlexApp());

class FlexApp extends StatefulWidget {
  const FlexApp({super.key});

  @override
  State<FlexApp> createState() => _FlexAppState();
}

class _FlexAppState extends State<FlexApp> {
  bool tight = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tight ? 'Sıkı pay' : 'Gevşek pay'),
              SizedBox(width: 300, height: 120, child: RowPanel(tight: tight)),
              TextButton(
                onPressed: () => setState(() => tight = !tight),
                child: const Text('Payı değiştir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RowPanel extends StatelessWidget {
  const RowPanel({this.tight = false, super.key});
  final bool tight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(
          width: 60,
          child: ColoredBox(
            key: ValueKey('fixed'),
            color: Colors.red,
            child: Center(child: Text('Sabit')),
          ),
        ),
        const Expanded(
          flex: 2,
          child: ColoredBox(
            key: ValueKey('expanded'),
            color: Colors.blue,
            child: Center(child: Text('Pay 2')),
          ),
        ),
        Flexible(
          flex: 1,
          fit: tight ? FlexFit.tight : FlexFit.loose,
          child: const SizedBox(
            width: 40,
            child: ColoredBox(
              key: ValueKey('flexible'),
              color: Colors.green,
              child: Center(child: Text('Dar')),
            ),
          ),
        ),
      ],
    );
  }
}
