import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

void main() => runApp(MaterialApp(home: PaintPage(counts: SceneCounts())));

enum SceneMode { widget, paint, boundary, backdropBoundary }

class SceneCounts {
  int motionBuilds = 0;
  int backgroundPaints = 0;
  int motionPaints = 0;

  List<int> snapshot() => [motionBuilds, backgroundPaints, motionPaints];
}

class PaintPage extends StatefulWidget {
  const PaintPage({super.key, required this.counts});

  final SceneCounts counts;

  @override
  State<PaintPage> createState() => _PaintPageState();
}

class _PaintPageState extends State<PaintPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController motion;
  final frames = <FrameTiming>[];
  SceneMode mode = SceneMode.widget;
  bool running = false;
  List<int> startCounts = [];
  Timer? finishTimer;

  @override
  void initState() {
    super.initState();
    motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..addStatusListener(finishAnimation);
    if (kProfileMode) {
      SchedulerBinding.instance.addTimingsCallback(recordFrames);
    }
  }

  void recordFrames(List<FrameTiming> batch) {
    if (running) frames.addAll(batch);
  }

  void runScene(SceneMode next) {
    startCounts = widget.counts.snapshot();
    frames.clear();
    setState(() {
      mode = next;
      running = true;
    });
    motion.forward(from: 0);
  }

  void finishAnimation(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      finishTimer = Timer(const Duration(milliseconds: 500), report);
    }
  }

  void report() {
    if (kProfileMode) {
      for (final frame in frames) {
        debugPrint(
          'F16_M05_FRAME ${jsonEncode([frame.frameNumber, frame.buildDuration.inMicroseconds, frame.rasterDuration.inMicroseconds])}',
        );
      }
      final end = widget.counts.snapshot();
      debugPrint(
        'F16_M05_RUN ${jsonEncode({
          'mode': mode.name,
          'counts': [for (var i = 0; i < end.length; i++) end[i] - startCounts[i]],
          'sampleCount': frames.length,
        })}',
      );
    }
    setState(() => running = false);
  }

  @override
  void dispose() {
    finishTimer?.cancel();
    if (kProfileMode) {
      SchedulerBinding.instance.removeTimingsCallback(recordFrames);
    }
    motion.dispose();
    super.dispose();
  }

  Widget movingLayer() {
    if (mode == SceneMode.widget) {
      return AnimatedBuilder(
        animation: motion,
        builder: (context, child) {
          widget.counts.motionBuilds++;
          return CustomPaint(
            painter: MovingPainter(widget.counts, progress: motion.value),
          );
        },
      );
    }
    final layer = CustomPaint(
      painter: MovingPainter(widget.counts, animation: motion),
    );
    return mode == SceneMode.boundary ? RepaintBoundary(child: layer) : layer;
  }

  Widget backdropLayer() {
    final layer = CustomPaint(painter: BackdropPainter(widget.counts));
    return mode == SceneMode.backdropBoundary
        ? RepaintBoundary(child: layer)
        : layer;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeniden çizim sınırı')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: running ? null : () => runScene(SceneMode.widget),
              child: const Text('Widget koşusu'),
            ),
            FilledButton(
              onPressed: running ? null : () => runScene(SceneMode.paint),
              child: const Text('Çizim koşusu'),
            ),
            FilledButton(
              onPressed: running ? null : () => runScene(SceneMode.boundary),
              child: const Text('Sınır koşusu'),
            ),
            FilledButton(
              onPressed: running
                  ? null
                  : () => runScene(SceneMode.backdropBoundary),
              child: const Text('Fon sınırı koşusu'),
            ),
            SizedBox(
              width: 240,
              height: 120,
              child: RepaintBoundary(
                child: Stack(
                  fit: StackFit.expand,
                  children: [backdropLayer(), movingLayer()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BackdropPainter extends CustomPainter {
  BackdropPainter(this.counts);

  final SceneCounts counts;

  @override
  void paint(Canvas canvas, Size size) {
    counts.backgroundPaints++;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.indigo);
  }

  @override
  bool shouldRepaint(covariant BackdropPainter oldDelegate) => false;
}

class MovingPainter extends CustomPainter {
  MovingPainter(this.counts, {this.progress = 0, this.animation})
    : super(repaint: animation);

  final SceneCounts counts;
  final double progress;
  final Animation<double>? animation;

  @override
  void paint(Canvas canvas, Size size) {
    counts.motionPaints++;
    final x = 20 + (size.width - 40) * (animation?.value ?? progress);
    canvas.drawCircle(
      Offset(x, size.height / 2),
      16,
      Paint()..color = Colors.amber,
    );
  }

  @override
  bool shouldRepaint(covariant MovingPainter oldDelegate) =>
      progress != oldDelegate.progress || animation != oldDelegate.animation;
}
