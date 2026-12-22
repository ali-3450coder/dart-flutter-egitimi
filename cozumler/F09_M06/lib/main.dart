import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(
    LifecycleApp(
      initialOperation: Future<void>.value(),
      onEvent: (event) => debugPrint(event),
    ),
  );
}

class LifecycleApp extends StatelessWidget {
  const LifecycleApp({
    required this.initialOperation,
    required this.onEvent,
    this.label = 'A',
    this.brightness = Brightness.light,
    super.key,
  });

  final Future<void> initialOperation;
  final void Function(String) onEvent;
  final String label;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Theme(
        data: ThemeData(brightness: brightness),
        child: LifecyclePanel(
          initialOperation: initialOperation,
          onEvent: onEvent,
          label: label,
        ),
      ),
    );
  }
}

class LifecyclePanel extends StatefulWidget {
  const LifecyclePanel({
    required this.initialOperation,
    required this.onEvent,
    required this.label,
    super.key,
  });

  final Future<void> initialOperation;
  final void Function(String) onEvent;
  final String label;

  @override
  State<LifecyclePanel> createState() => _LifecyclePanelState();
}

class _LifecyclePanelState extends State<LifecyclePanel> {
  String _status = 'bekliyor';
  late Brightness _brightness;
  late void Function(String) _record;

  @override
  void initState() {
    super.initState();
    _record = widget.onEvent;
    _record('initState');
    unawaited(_finish(widget.initialOperation));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _brightness = Theme.of(context).brightness;
    _record('didChangeDependencies:${_brightness.name}');
  }

  @override
  void didUpdateWidget(covariant LifecyclePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _record = widget.onEvent;
    _record('didUpdateWidget:${oldWidget.label}->${widget.label}');
  }

  Future<void> _finish(Future<void> operation) async {
    String nextStatus;
    try {
      await operation;
      nextStatus = 'tamam';
    } catch (_) {
      nextStatus = 'hata';
    }
    if (!mounted) {
      _record('ignored');
      return;
    }
    setState(() {
      _status = nextStatus;
    });
    _record('result:$nextStatus');
  }

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('${widget.label}/${_brightness.name}/$_status'));
  }

  @override
  void deactivate() {
    _record('deactivate');
    super.deactivate();
  }

  @override
  void dispose() {
    _record('dispose');
    super.dispose();
  }
}
