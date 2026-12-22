import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

void main() => runApp(const MaterialApp(home: ProfilePage()));

bool overBudget(Duration work, int refreshHz) =>
    work.inMicroseconds * refreshHz > Duration.microsecondsPerSecond;

void simulateExpensiveWork() {
  final timer = Stopwatch()..start();
  while (timer.elapsedMicroseconds < 65000) {
    // Ölçülebilir bir UI darboğazı için yalnız laboratuvar yükü.
  }
}

enum RunMode { baseline, optimized }

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.simulateWork = simulateExpensiveWork});

  final VoidCallback simulateWork;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  static const referenceHz = 60;
  late final AnimationController motion;
  final timings = <FrameTiming>[];
  RunMode? activeRun;
  Timer? flushTimer;
  String status = 'Hazır';

  @override
  void initState() {
    super.initState();
    motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..addStatusListener(finishAnimation);
    if (kProfileMode) {
      SchedulerBinding.instance.addTimingsCallback(recordTimings);
    }
  }

  void recordTimings(List<FrameTiming> batch) {
    if (activeRun != null) timings.addAll(batch);
  }

  void startRun(RunMode mode) {
    timings.clear();
    setState(() {
      activeRun = mode;
      status = 'Ölçülüyor';
    });
    motion.forward(from: 0);
  }

  void finishAnimation(AnimationStatus animationStatus) {
    if (animationStatus != AnimationStatus.completed) return;
    flushTimer = Timer(const Duration(milliseconds: 500), publishRun);
  }

  void publishRun() {
    final mode = activeRun!;
    if (kProfileMode) {
      final samples = [
        for (final frame in timings)
          [
            frame.frameNumber,
            frame.buildDuration.inMicroseconds,
            frame.rasterDuration.inMicroseconds,
            frame.totalSpan.inMicroseconds,
          ],
      ];
      final uiOver = timings
          .where((frame) => overBudget(frame.buildDuration, referenceHz))
          .length;
      for (final sample in samples) {
        debugPrint('F16_M04_PROFILE_FRAME ${jsonEncode(sample)}');
      }
      debugPrint(
        'F16_M04_PROFILE ${jsonEncode({'mode': mode.name, 'referenceHz': referenceHz, 'uiOver': uiOver, 'sampleCount': samples.length})}',
      );
    }
    setState(() {
      status = 'Tamamlandı: ${mode.name}';
      activeRun = null;
    });
  }

  @override
  void dispose() {
    flushTimer?.cancel();
    if (kProfileMode) {
      SchedulerBinding.instance.removeTimingsCallback(recordTimings);
    }
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kare bütçesi')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(status),
            FilledButton(
              onPressed: activeRun == null
                  ? () => startRun(RunMode.baseline)
                  : null,
              child: const Text('Yavaş koşu'),
            ),
            FilledButton(
              onPressed: activeRun == null
                  ? () => startRun(RunMode.optimized)
                  : null,
              child: const Text('Hafif koşu'),
            ),
            SizedBox(
              width: 240,
              height: 48,
              child: AnimatedBuilder(
                animation: motion,
                builder: (context, child) {
                  final mode = activeRun;
                  if (mode != null && motion.isAnimating) {
                    Timeline.timeSync('f16m04.${mode.name}.frame_work', () {
                      if (mode == RunMode.baseline) widget.simulateWork();
                    });
                  }
                  return Align(
                    alignment: Alignment(2 * motion.value - 1, 0),
                    child: child,
                  );
                },
                child: const ColoredBox(
                  color: Colors.teal,
                  child: SizedBox(width: 28, height: 28),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
