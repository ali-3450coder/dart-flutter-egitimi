import 'package:flutter/material.dart';

import 'client.dart';

void main() {
  const port = String.fromEnvironment('SENTINEL_PORT', defaultValue: '8765');
  runApp(
    MaterialApp(
      home: SentinelView(
        load: SentinelClient(
          Uri.http('127.0.0.1:$port', '/events'),
          'demo',
        ).read,
      ),
    ),
  );
}

class SentinelView extends StatefulWidget {
  const SentinelView({required this.load, super.key});

  final Future<SentinelResult?> Function() load;

  @override
  State<SentinelView> createState() => _SentinelViewState();
}

class _SentinelViewState extends State<SentinelView> {
  late final Future<SentinelResult?> _future = widget.load();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sentinel Desk')),
      body: FutureBuilder<SentinelResult?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Text('Yükleniyor');
          }
          final view = snapshot.data;
          if (view == null || snapshot.hasError)
            return const Text('Erişilemiyor');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(view.title),
              Text('Kaynaklar: ${view.sources.join(', ')}'),
            ],
          );
        },
      ),
    );
  }
}
