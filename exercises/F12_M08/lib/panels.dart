import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'counter_model.dart';

// Yalnız laboratuvar ölçümü: bildirim ve UI güncellemesi üretmez.
class BuildMeter {
  int broad = 0;
  int selected = 0;
}

class BroadPanel extends StatelessWidget {
  const BroadPanel({super.key, required this.meter});
  final BuildMeter meter;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CounterModel>().state;
    meter.broad++;
    return Text(
      'Geniş P:${state.primary} S:${state.secondary} | build:${meter.broad}',
    );
  }
}

class SelectedPanel extends StatelessWidget {
  const SelectedPanel({super.key, required this.meter});
  final BuildMeter meter;

  @override
  Widget build(BuildContext context) {
    // Görev: yalnız birincil değere abone ol.
    final primary = context.watch<CounterModel>().state.primary;
    meter.selected++;
    return Text('Dar P:$primary | build:${meter.selected}');
  }
}
