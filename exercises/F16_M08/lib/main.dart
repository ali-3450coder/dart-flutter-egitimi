import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MaterialApp(home: JobsPage()));

class JobSnapshot {
  const JobSnapshot({
    this.enabled = false,
    this.completed = 0,
    this.posted = false,
    this.background = false,
    this.active = false,
  });

  final bool enabled;
  final int completed;
  final bool posted;
  final bool background;
  final bool active;
}

class JobApi {
  const JobApi();

  static const channel = MethodChannel('egitim/f16_m08/jobs');

  Future<bool> requestNotifications() async =>
      await channel.invokeMethod<bool>('requestNotifications') ?? false;

  Future<bool> schedule(int number) async {
    if (!(await snapshot()).enabled) return false;
    return await channel.invokeMethod<bool>('schedule', {'number': number}) ??
        false;
  }

  Future<JobSnapshot> snapshot() async {
    final values = await channel.invokeMapMethod<String, Object?>('snapshot');
    if (values == null) throw StateError('Görev özeti gelmedi');
    return JobSnapshot(
      enabled: values['enabled'] as bool,
      completed: values['completed'] as int,
      posted: values['posted'] as bool,
      background: values['background'] as bool,
      active: values['active'] as bool,
    );
  }
}

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> with WidgetsBindingObserver {
  final api = const JobApi();
  JobSnapshot state = const JobSnapshot();
  bool asking = false;
  String status = 'Hazır';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState next) {
    if (next == AppLifecycleState.resumed) unawaited(refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void record(String phase, Map<String, Object?> values) {
    if (kProfileMode) {
      debugPrint('F16_M08_APP ${jsonEncode({'phase': phase, ...values})}');
    }
  }

  Future<void> refresh({bool trace = false}) async {
    try {
      final result = await api.snapshot();
      if (!mounted) return;
      setState(() => state = result);
      if (trace) {
        record('snapshot', {
          'enabled': result.enabled,
          'completed': result.completed,
          'posted': result.posted,
          'background': result.background,
          'active': result.active,
        });
      }
    } catch (_) {
      if (mounted) setState(() => status = 'Görev durumu okunamadı');
    }
  }

  Future<void> askPermission() async {
    setState(() => asking = true);
    try {
      final allowed = await api.requestNotifications();
      if (!mounted) return;
      setState(() => status = allowed ? 'Bildirim açık' : 'Bildirim kapalı');
      record('permission', {'allowed': allowed});
      await refresh();
    } catch (_) {
      if (mounted) setState(() => status = 'İzin isteği başarısız');
    } finally {
      if (mounted) setState(() => asking = false);
    }
  }

  Future<void> queue() async {
    final number = state.completed + 1;
    try {
      final accepted = await api.schedule(number);
      if (!mounted) return;
      setState(
        () => status = accepted ? 'Görev sıraya alındı' : 'Görev alınmadı',
      );
      record('schedule', {'number': number, 'accepted': accepted});
    } catch (_) {
      if (mounted) setState(() => status = 'Görev isteği başarısız');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Arka plan görevi')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(status),
            Text('Bildirim: ${state.enabled ? "açık" : "kapalı"}'),
            Text('Tamamlanan görev: ${state.completed}'),
            Text('Sistemde aktif bildirim: ${state.active ? "var" : "yok"}'),
            FilledButton(
              onPressed: asking ? null : askPermission,
              child: const Text('Bildirim izni iste'),
            ),
            FilledButton(onPressed: queue, child: const Text('Görevi sırala')),
            FilledButton(
              onPressed: () => refresh(trace: true),
              child: const Text('Durumu yenile'),
            ),
          ],
        ),
      ),
    );
  }
}
