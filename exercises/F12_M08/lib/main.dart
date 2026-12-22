import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'counter_model.dart';
import 'panels.dart';

void main() => runApp(MeasureApp(meter: BuildMeter()));

class MeasureApp extends StatefulWidget {
  const MeasureApp({super.key, required this.meter});
  final BuildMeter meter;

  @override
  State<MeasureApp> createState() => _MeasureAppState();
}

class _MeasureAppState extends State<MeasureApp> {
  int _revision = 0;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CounterModel>(
      create: (_) => CounterModel(),
      child: MaterialApp(
        home: MeasurePage(
          meter: widget.meter,
          revision: _revision,
          rebuildParent: () => setState(() => _revision++),
        ),
      ),
    );
  }
}

class MeasurePage extends StatelessWidget {
  const MeasurePage({
    super.key,
    required this.meter,
    required this.revision,
    required this.rebuildParent,
  });
  final BuildMeter meter;
  final int revision;
  final VoidCallback rebuildParent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Build laboratuvarı')),
      body: Column(
        children: [
          Text('Üst sürüm: $revision'),
          BroadPanel(meter: meter),
          SelectedPanel(meter: meter),
          TextButton(
            onPressed: () => context.read<CounterModel>().incrementPrimary(),
            child: const Text('Birincili artır'),
          ),
          TextButton(
            onPressed: () => context.read<CounterModel>().incrementSecondary(),
            child: const Text('İkincili artır'),
          ),
          TextButton(
            onPressed: () => context.read<CounterModel>().publishSameValues(),
            child: const Text('Aynı değerler'),
          ),
          TextButton(
            onPressed: rebuildParent,
            child: const Text('Üst ağacı yeniden kur'),
          ),
        ],
      ),
    );
  }
}
