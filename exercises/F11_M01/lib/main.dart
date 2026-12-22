import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const GestureApp());

class GestureApp extends StatelessWidget {
  const GestureApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('Gesture ve focus')),
      body: const SafeArea(child: GestureBoard()),
    ),
  );
}

class GestureBoard extends StatefulWidget {
  const GestureBoard({super.key});

  @override
  State<GestureBoard> createState() => _GestureBoardState();
}

class _GestureBoardState extends State<GestureBoard> {
  final FocusNode actionFocus = FocusNode(debugLabel: 'işlem kartı');
  int count = 0;
  int inspections = 0;
  bool focused = false;

  void performAction() {
    // TODO: İşlem sonrası kart odağını geri iste.
    setState(() => count++);
  }

  KeyEventResult handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      // TODO: Aynı eylemi çağır ve işlenen tuşu bildir.
      return KeyEventResult.ignored;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    actionFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Kart: tıkla veya odaklayıp Enter / Boşluk kullan.'),
          const Text('Uzun basma yalnız inceleme yapar.'),
          const SizedBox(height: 16),
          Focus(
            focusNode: actionFocus,
            onFocusChange: (value) => setState(() => focused = value),
            onKeyEvent: handleKey,
            child: Semantics(
              button: true,
              label: 'İşlem kartı',
              onTap: performAction,
              excludeSemantics: true,
              child: GestureDetector(
                key: const ValueKey('card'),
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: performAction,
                onLongPress: () => setState(() => inspections++),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: focused
                        ? Colors.amber.shade100
                        : Colors.grey.shade200,
                    border: Border.all(
                      color: focused ? Colors.indigo : Colors.grey,
                      width: 3,
                    ),
                  ),
                  child: Text(focused ? 'Kart odakta' : 'Kart odakta değil'),
                ),
              ),
            ),
          ),
          Text('İşlem: $count'),
          Text('İnceleme: $inspections'),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('recover'),
            onPressed: actionFocus.requestFocus,
            child: const Text('Kartı odakla'),
          ),
          TextButton(
            key: const ValueKey('other'),
            onPressed: () {},
            child: const Text('Diğer kontrol'),
          ),
        ],
      ),
    );
  }
}
