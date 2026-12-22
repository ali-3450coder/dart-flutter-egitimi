import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: TargetPage()));

class PaintCounter {
  int count = 0;
}

class TargetPage extends StatefulWidget {
  const TargetPage({super.key});

  @override
  State<TargetPage> createState() => _TargetPageState();
}

class _TargetPageState extends State<TargetPage> {
  bool selected = false;
  int unrelatedTaps = 0;
  final counter = PaintCounter();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(selected ? 'Seçildi' : 'Seçim yok')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.deferToChild,
              onTap: () => setState(() => selected = !selected),
              child: RepaintBoundary(
                child: CustomPaint(
                  key: const ValueKey('target_canvas'),
                  size: const Size.square(240),
                  painter: TargetPainter(selected, counter),
                ),
              ),
            ),
            Text('İlgisiz tetikleme: $unrelatedTaps'),
            FilledButton(
              onPressed: () => setState(() => unrelatedTaps++),
              child: const Text('İlgisiz yeniden kurulum'),
            ),
          ],
        ),
      ),
    );
  }
}

class TargetPainter extends CustomPainter {
  const TargetPainter(this.selected, this.counter);

  static const center = Offset(120, 120);
  static const radius = 60.0;
  final bool selected;
  final PaintCounter counter;

  @override
  void paint(Canvas canvas, Size size) {
    counter.count++;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.grey.shade200);
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = selected ? Colors.teal : Colors.indigo,
    );
  }

  @override
  bool hitTest(Offset position) {
    return (position - center).distanceSquared <= radius * radius;
  }

  @override
  bool shouldRepaint(covariant TargetPainter oldDelegate) {
    return selected != oldDelegate.selected;
  }
}
