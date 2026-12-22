import 'package:flutter/material.dart';

Axis actionAxis(double maxWidth) =>
    maxWidth >= 600 ? Axis.horizontal : Axis.vertical;

void main() => runApp(const MaterialApp(home: InputLab()));

class InputLab extends StatefulWidget {
  const InputLab({super.key});

  @override
  State<InputLab> createState() => _InputLabState();
}

class _InputLabState extends State<InputLab> {
  int _count = 0;

  final _buttonStyle = ButtonStyle(
    side: WidgetStateProperty.resolveWith((states) {
      return states.contains(WidgetState.focused)
          ? const BorderSide(color: Colors.black, width: 3)
          : const BorderSide(color: Colors.transparent, width: 3);
    }),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Web girdi laboratuvari')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(liveRegion: true, child: Text('Sayac: $_count')),
            const SizedBox(height: 16),
            FocusTraversalGroup(
              policy: OrderedTraversalPolicy(),
              child: Wrap(
                direction: actionAxis(constraints.maxWidth),
                spacing: 12,
                runSpacing: 12,
                children: [
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(1),
                    child: FilledButton(
                      style: _buttonStyle,
                      onPressed: () => setState(() => _count++),
                      child: const Text('Sayaci artir'),
                    ),
                  ),
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(2),
                    child: OutlinedButton(
                      style: _buttonStyle,
                      onPressed: () => setState(() => _count = 0),
                      child: const Text('Sayaci sifirla'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
