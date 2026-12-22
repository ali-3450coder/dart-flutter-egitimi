import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: AnimationPage()));

class AnimationPage extends StatefulWidget {
  const AnimationPage({super.key});

  @override
  State<AnimationPage> createState() => _AnimationPageState();
}

class _AnimationPageState extends State<AnimationPage>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 800);
  bool _implicitVisible = true;
  bool _explicitVisible = true;
  bool _wide = false;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _duration,
      value: 1,
    );
  }

  void _toggleExplicit() {
    _explicitVisible = !_explicitVisible;
    if (_explicitVisible) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Animasyon laboratuvarı')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Örtük · easeIn'),
            AnimatedOpacity(
              key: const ValueKey('implicit'),
              opacity: _implicitVisible ? 1 : 0,
              duration: _duration,
              curve: Curves.easeIn,
              child: const SizedBox(
                width: 120,
                height: 48,
                child: ColoredBox(color: Colors.teal),
              ),
            ),
            FilledButton(
              onPressed: () => setState(() {
                _implicitVisible = !_implicitVisible;
              }),
              child: const Text('Örtük geçiş'),
            ),
            const SizedBox(height: 24),
            const Text('Açık · doğrusal'),
            FadeTransition(
              key: const ValueKey('explicit'),
              opacity: _controller,
              child: const SizedBox(
                width: 120,
                height: 48,
                child: ColoredBox(color: Colors.indigo),
              ),
            ),
            FilledButton(
              onPressed: _toggleExplicit,
              child: const Text('Açık geçiş'),
            ),
            const SizedBox(height: 24),
            const Text('Örtük · TweenAnimationBuilder'),
            TweenAnimationBuilder<double>(
              key: const ValueKey('tween'),
              tween: Tween<double>(begin: 80, end: _wide ? 160 : 80),
              duration: _duration,
              curve: Curves.easeInOut,
              builder: (context, width, child) {
                return SizedBox(
                  width: width,
                  height: 48,
                  child: const ColoredBox(color: Colors.deepOrange),
                );
              },
            ),
            FilledButton(
              onPressed: () => setState(() {
                _wide = !_wide;
              }),
              child: const Text('Genişlik geçişi'),
            ),
          ],
        ),
      ),
    );
  }
}
