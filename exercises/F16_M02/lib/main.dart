import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: TargetPage()));

class TargetPage extends StatefulWidget {
  const TargetPage({super.key});

  @override
  State<TargetPage> createState() => _TargetPageState();
}

class _TargetPageState extends State<TargetPage> {
  bool selected = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(selected ? 'Seçildi' : 'Seçim yok')),
      body: Center(
        child: GestureDetector(
          behavior: HitTestBehavior.deferToChild,
          onTap: () => setState(() => selected = !selected),
          child: CustomPaint(
            key: const ValueKey('target_canvas'),
            size: const Size.square(240),
            painter: TargetPainter(selected),
          ),
        ),
      ),
    );
  }
}

class TargetPainter extends CustomPainter {
  const TargetPainter(this.selected);

  static const center = Offset(120, 120);
  static const radius = 60.0;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.grey.shade200);
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = selected ? Colors.teal : Colors.indigo,
    );
  }

  @override
  bool hitTest(Offset position) {
    final delta = position - center;
    return delta.dx.abs() <= radius && delta.dy.abs() <= radius;
  }

  @override
  bool shouldRepaint(covariant TargetPainter oldDelegate) {
    return selected != oldDelegate.selected;
  }
}
